import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../linux/keysym.dart';
import 'xkb_bindings.dart';

/// The names the desktop gives to a layout, such as `us` or `latam`.
typedef KeyboardLayoutNames = ({
  String model,
  String layout,
  String variant,
  String options,
});

/// Keys to hold down together, in order, by the number the kernel gives them.
typedef KeyChord = List<int>;

/// What the keys of a layout write. Wayland does not tell it to the programs
/// that only send keys, so it is built from the name of the layout.
class KeyboardLayout {
  KeyboardLayout._(this._chordByKeysym, this._chordsByRune);

  /// Returns null when the system does not know the layout. Throws an
  /// [ArgumentError] when libxkbcommon is missing or too old.
  static KeyboardLayout? load(KeyboardLayoutNames names, String locale) =>
      _KeyboardLayoutLoader(XkbBindings()).load(names, locale);

  final Map<int, KeyChord> _chordByKeysym;
  final Map<int, List<KeyChord>> _chordsByRune;

  /// Returns null when the layout has no key for [keysym].
  KeyChord? chordOf(int keysym) => _chordByKeysym[keysym];

  /// The chords that write [text] one after the other, or null when the layout
  /// cannot write all of it.
  List<KeyChord>? chordsOf(String text) {
    final chords = <KeyChord>[];
    for (final rune in text.runes) {
      final runeChords = _chordsByRune[rune];
      if (runeChords == null) return null;
      chords.addAll(runeChords);
    }
    return chords;
  }
}

class _KeyboardLayoutLoader {
  _KeyboardLayoutLoader(this._xkb);

  static const String _rules = 'evdev';
  static const int _noFlags = 0;
  static const int _onlyLayout = 0;

  // The keycodes of XKB start eight places after those of the kernel.
  static const int _kernelKeycodeOffset = 8;

  static const int _shiftMask = 0x01;
  static const int _altGrMask = 0x80;
  static const List<int> _usableModifiers = [
    0,
    _shiftMask,
    _altGrMask,
    _shiftMask | _altGrMask,
  ];
  static const int _maxMasksPerLevel = 8;

  static const int _firstDeadKeysym = 0xFE50;
  static const int _lastDeadKeysym = 0xFE93;
  static const int _composedLength = 2;

  // Keypad keys write something else when Num Lock is off.
  static const int _firstKeypadKeysym = 0xFF80;
  static const int _lastKeypadKeysym = 0xFFBD;

  static const int _lineFeed = 0x0A;
  static const int _tab = 0x09;
  static const int _firstPrintableRune = 0x20;
  static const int _deleteRune = 0x7F;

  final XkbBindings _xkb;
  final Map<int, KeyChord> _chordByKeysym = {};
  final Map<int, List<KeyChord>> _chordsByRune = {};

  KeyboardLayout? load(KeyboardLayoutNames names, String locale) {
    final context = _xkb.newContext(_noFlags);
    if (context == nullptr) return null;
    try {
      if (!_readKeymap(context, names)) return null;
      _readComposedCharacters(context, locale);
    } finally {
      _xkb.freeContext(context);
    }
    return KeyboardLayout._(_chordByKeysym, _chordsByRune);
  }

  bool _readKeymap(XkbPointer context, KeyboardLayoutNames names) =>
      using((arena) {
        final ruleNames = arena<XkbRuleNames>();
        ruleNames.ref
          ..rules = _rules.toNativeUtf8(allocator: arena)
          ..model = names.model.toNativeUtf8(allocator: arena)
          ..layout = names.layout.toNativeUtf8(allocator: arena)
          ..variant = names.variant.toNativeUtf8(allocator: arena)
          ..options = names.options.toNativeUtf8(allocator: arena);
        final keymap = _xkb.newKeymap(context, ruleNames, _noFlags);
        if (keymap == nullptr) return false;
        try {
          _addChords(_readStrokes(keymap, arena));
        } finally {
          _xkb.freeKeymap(keymap);
        }
        return true;
      });

  /// Every key with the modifiers that give it each of its meanings.
  List<({int keysym, int keycode, int modifiers})> _readStrokes(
    XkbPointer keymap,
    Arena arena,
  ) {
    final strokes = <({int keysym, int keycode, int modifiers})>[];
    final keysyms = arena<Pointer<Uint32>>();
    final masks = arena<Uint32>(_maxMasksPerLevel);
    final lastKeycode = _xkb.lastKeycode(keymap);
    for (
      var keycode = _xkb.firstKeycode(keymap);
      keycode <= lastKeycode;
      keycode++
    ) {
      final levelCount = _xkb.levelCount(keymap, keycode, _onlyLayout);
      for (var level = 0; level < levelCount; level++) {
        final keysymCount = _xkb.keysymsByLevel(
          keymap,
          keycode,
          _onlyLayout,
          level,
          keysyms,
        );
        if (keysymCount != 1) continue;
        final maskCount = _xkb.modifiersForLevel(
          keymap,
          keycode,
          _onlyLayout,
          level,
          masks,
          _maxMasksPerLevel,
        );
        for (final modifiers in masks.asTypedList(maskCount)) {
          strokes.add((
            keysym: keysyms.value.value,
            keycode: keycode - _kernelKeycodeOffset,
            modifiers: modifiers,
          ));
        }
      }
    }
    return strokes;
  }

  /// Keeps the simplest way of reaching each keysym.
  void _addChords(List<({int keysym, int keycode, int modifiers})> strokes) {
    for (final modifiers in _usableModifiers) {
      for (final stroke in strokes) {
        if (stroke.modifiers != modifiers) continue;
        final chord = _chordWith(modifiers, stroke.keycode);
        if (chord == null) continue;
        _chordByKeysym.putIfAbsent(stroke.keysym, () => chord);
      }
    }
    _chordByKeysym.forEach((keysym, chord) {
      if (keysym >= _firstKeypadKeysym && keysym <= _lastKeypadKeysym) return;
      final rune = _xkb.keysymToRune(keysym);
      if (rune < _firstPrintableRune || rune == _deleteRune) return;
      _chordsByRune.putIfAbsent(rune, () => [chord]);
    });
    final controlKeysymByRune = {_lineFeed: Keysym.enter, _tab: Keysym.tab};
    controlKeysymByRune.forEach((rune, keysym) {
      final chord = _chordByKeysym[keysym];
      if (chord != null) _chordsByRune[rune] = [chord];
    });
  }

  /// Returns null when the layout has no key for one of the [modifiers].
  KeyChord? _chordWith(int modifiers, int keycode) {
    final modifierKeysyms = [
      if (modifiers & _shiftMask != 0) Keysym.shift,
      if (modifiers & _altGrMask != 0) Keysym.altGr,
    ];
    final chord = <int>[];
    for (final keysym in modifierKeysyms) {
      final modifierChord = _chordByKeysym[keysym];
      if (modifierChord == null || modifierChord.length != 1) return null;
      chord.addAll(modifierChord);
    }
    return [...chord, keycode];
  }

  /// Adds the characters written with a dead key and another one, such as the
  /// accented vowels of the Spanish layouts.
  void _readComposedCharacters(XkbPointer context, String locale) =>
      using((arena) {
        final table = _xkb.newComposeTable(
          context,
          locale.toNativeUtf8(allocator: arena),
          _noFlags,
        );
        // Without a table, those characters count as missing from the layout.
        if (table == nullptr) return;
        final iterator = _xkb.newComposeIterator(table);
        try {
          final length = arena<Size>();
          for (
            var entry = _xkb.nextComposeEntry(iterator);
            entry != nullptr;
            entry = _xkb.nextComposeEntry(iterator)
          ) {
            final sequence = _xkb.composeSequence(entry, length);
            if (length.value != _composedLength) continue;
            _addComposed(_xkb.composeResult(entry), sequence[0], sequence[1]);
          }
        } finally {
          _xkb
            ..freeComposeIterator(iterator)
            ..freeComposeTable(table);
        }
      });

  void _addComposed(int composedKeysym, int deadKeysym, int baseKeysym) {
    if (!_isDead(deadKeysym) || _isDead(baseKeysym)) return;
    final rune = _xkb.keysymToRune(composedKeysym);
    final deadChord = _chordByKeysym[deadKeysym];
    final baseChord = _chordByKeysym[baseKeysym];
    if (rune < _firstPrintableRune || deadChord == null || baseChord == null) {
      return;
    }
    _chordsByRune.putIfAbsent(rune, () => [deadChord, baseChord]);
  }

  bool _isDead(int keysym) =>
      keysym >= _firstDeadKeysym && keysym <= _lastDeadKeysym;
}
