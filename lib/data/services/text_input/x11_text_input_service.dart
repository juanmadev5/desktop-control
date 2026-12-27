import 'dart:ffi';
import 'dart:math';

import 'package:ffi/ffi.dart';

import '../../../domain/models/control_exception.dart';
import '../x11/x11_bindings.dart';
import '../x11/x11_connection.dart';
import 'text_input_service.dart';

/// Types text on X11 with the keys of the active layout. Characters the layout
/// lacks are assigned to keycodes it leaves unused.
class X11TextInputService implements TextInputService {
  const X11TextInputService();

  @override
  Future<void> typeText(String text) async {
    final connection = X11Connection.open(
      ControlErrorCode.textInputUnavailable,
    );
    try {
      await _X11TypingSession(
        connection.bindings,
        connection.display,
      ).type(text);
    } finally {
      connection.close();
    }
  }
}

class _KeyStroke {
  const _KeyStroke(this.keycode, this.modifiers);

  final int keycode;
  final int modifiers;
}

class _X11TypingSession {
  _X11TypingSession(this._bindings, this._display);

  static const int _lineFeed = 0x0A;
  static const int _tab = 0x09;
  static const int _lastLatin1Rune = 0xFF;
  static const int _noSymbol = 0;
  static const int _returnKeysym = 0xFF0D;
  static const int _tabKeysym = 0xFF09;
  static const int _shiftKeysym = 0xFFE1;
  static const int _altGrKeysym = 0xFE03;
  static const int _unicodeKeysymFlag = 0x01000000;
  static const int _coreKeyboard = 0x0100;
  static const int _shiftMask = 0x01;
  static const int _capsLockMask = 0x02;
  static const int _altGrMask = 0x80;
  static const int _groupShift = 13;
  static const List<int> _modifierCombinations = [
    0,
    _shiftMask,
    _altGrMask,
    _shiftMask | _altGrMask,
  ];

  // Applications reload the keyboard mapping asynchronously, so a key pressed
  // or reassigned too soon would be read with the wrong mapping.
  static const Duration _mappingSettleDelay = Duration(milliseconds: 150);

  // Every reassignment stalls the X server, and with it the whole desktop, for
  // tens of milliseconds. Pausing lets it attend to everything else.
  static const Duration _reassignmentPause = Duration(milliseconds: 50);
  static const Duration _keyDelay = Duration(milliseconds: 4);

  final X11Bindings _bindings;
  final DisplayPointer _display;
  final Map<int, _KeyStroke> _strokeByKeysym = {};
  final Map<int, int> _keycodeByModifier = {};
  final List<int> _unusedKeycodes = [];
  final Map<int, int> _assignedKeysymByKeycode = {};
  int _columnCount = 1;

  Future<void> type(String text) async {
    final keyboardState = _readKeyboardState();
    _readLayout(keyboardState.group);
    final isCapsLockOn = keyboardState.lockedModifiers & _capsLockMask != 0;
    if (isCapsLockOn) _setCapsLock(isOn: false);
    try {
      final keysyms = text.runes.map(_keysymOf).toList();
      var position = 0;
      while (position < keysyms.length) {
        await _assignMissing(keysyms.skip(position));
        position += await _typeAvailable(keysyms.skip(position));
      }
    } finally {
      if (isCapsLockOn) _setCapsLock(isOn: true);
      _bindings.sync(_display, X11Argument.keepEvents);
    }
  }

  ({int group, int lockedModifiers}) _readKeyboardState() => using((arena) {
    final state = arena<XkbState>();
    _bindings.getKeyboardState(_display, _coreKeyboard, state);
    return (group: state.ref.group, lockedModifiers: state.ref.lockedModifiers);
  });

  void _readLayout(int group) => using((arena) {
    final firstKeycode = arena<Int>();
    final lastKeycode = arena<Int>();
    final keysymsPerKeycode = arena<Int>();
    _bindings.displayKeycodes(_display, firstKeycode, lastKeycode);
    final keycodeCount = lastKeycode.value - firstKeycode.value + 1;
    final mapping = _bindings.getKeyboardMapping(
      _display,
      firstKeycode.value,
      keycodeCount,
      keysymsPerKeycode,
    );
    if (mapping == nullptr) {
      throw const ControlException(
        ControlErrorCode.textInputUnavailable,
        'The keyboard layout could not be read',
      );
    }
    _columnCount = keysymsPerKeycode.value;
    for (var i = 0; i < keycodeCount; i++) {
      _classifyKeycode(firstKeycode.value + i, {
        for (var column = 0; column < _columnCount; column++)
          mapping[i * _columnCount + column],
      });
    }
    _bindings.free(mapping.cast());

    final lookedUpKeysym = arena<UnsignedLong>();
    final ignoredModifiers = arena<UnsignedInt>();
    for (final modifiers in _modifierCombinations) {
      for (var i = 0; i < keycodeCount; i++) {
        final keycode = firstKeycode.value + i;
        final isFound = _bindings.lookupKeysym(
          _display,
          keycode,
          group << _groupShift | modifiers,
          ignoredModifiers,
          lookedUpKeysym,
        );
        if (isFound == 0 || lookedUpKeysym.value == _noSymbol) continue;
        _strokeByKeysym.putIfAbsent(
          lookedUpKeysym.value,
          () => _KeyStroke(keycode, modifiers),
        );
      }
    }
    _keepReachableStrokes();
  });

  /// A key with the same keysym in every column was assigned by an earlier
  /// text: layouts never define one like that.
  void _classifyKeycode(int keycode, Set<int> distinctKeysyms) {
    if (distinctKeysyms.length != 1) return;
    if (distinctKeysyms.single == _noSymbol) {
      _unusedKeycodes.add(keycode);
      return;
    }
    if (_columnCount > 1) {
      _assignedKeysymByKeycode[keycode] = distinctKeysyms.single;
    }
  }

  /// Drops the strokes that need a modifier the layout has no key for.
  void _keepReachableStrokes() {
    const keysymByModifier = {
      _shiftMask: _shiftKeysym,
      _altGrMask: _altGrKeysym,
    };
    var unreachableModifiers = 0;
    keysymByModifier.forEach((modifier, keysym) {
      final modifierStroke = _strokeByKeysym[keysym];
      if (modifierStroke == null || modifierStroke.modifiers != 0) {
        unreachableModifiers |= modifier;
        return;
      }
      _keycodeByModifier[modifier] = modifierStroke.keycode;
    });
    _strokeByKeysym.removeWhere(
      (_, stroke) => stroke.modifiers & unreachableModifiers != 0,
    );
  }

  /// Assigns as many missing keysyms as fit, in the order they will be typed.
  /// They stay assigned afterwards so that later texts need no reassignment.
  Future<void> _assignMissing(Iterable<int> keysyms) async {
    final missingKeysyms = keysyms
        .where((keysym) => !_strokeByKeysym.containsKey(keysym))
        .toSet();
    if (missingKeysyms.isEmpty) return;
    final upcomingKeysyms = keysyms.toSet();
    final reusableKeycodes = [
      ..._unusedKeycodes,
      for (final MapEntry(key: keycode, value: keysym)
          in _assignedKeysymByKeycode.entries)
        if (!upcomingKeysyms.contains(keysym)) keycode,
    ];
    if (reusableKeycodes.isEmpty) {
      reusableKeycodes.addAll(_assignedKeysymByKeycode.keys);
    }
    if (reusableKeycodes.isEmpty) {
      throw const ControlException(
        ControlErrorCode.textInputUnavailable,
        'The keyboard layout has no unused keycodes',
      );
    }
    final assignmentCount = min(missingKeysyms.length, reusableKeycodes.length);
    // Keys already typed must be read before their keycode changes meaning.
    await Future<void>.delayed(_reassignmentPause);
    for (var i = 0; i < assignmentCount; i++) {
      _assign(reusableKeycodes[i], missingKeysyms.elementAt(i));
      await Future<void>.delayed(_reassignmentPause);
    }
    await Future<void>.delayed(_mappingSettleDelay);
  }

  void _assign(int keycode, int keysym) {
    _strokeByKeysym
      ..remove(_assignedKeysymByKeycode[keycode])
      ..[keysym] = _KeyStroke(keycode, 0);
    _unusedKeycodes.remove(keycode);
    _assignedKeysymByKeycode[keycode] = keysym;
    using((arena) {
      // Filling every column makes the key independent of group and Shift.
      final columns = arena<UnsignedLong>(_columnCount);
      for (var i = 0; i < _columnCount; i++) {
        columns[i] = keysym;
      }
      _bindings.changeKeyboardMapping(
        _display,
        keycode,
        _columnCount,
        columns,
        1,
      );
    });
    _bindings.sync(_display, X11Argument.keepEvents);
  }

  Future<int> _typeAvailable(Iterable<int> keysyms) async {
    var typedCount = 0;
    for (final keysym in keysyms) {
      final stroke = _strokeByKeysym[keysym];
      if (stroke == null) break;
      _press(stroke);
      typedCount++;
      await Future<void>.delayed(_keyDelay);
    }
    return typedCount;
  }

  void _press(_KeyStroke stroke) {
    final modifierKeycodes = [
      for (final MapEntry(key: modifier, value: keycode)
          in _keycodeByModifier.entries)
        if (stroke.modifiers & modifier != 0) keycode,
    ];
    for (final keycode in modifierKeycodes) {
      _bindings.fakeKeyEvent(
        _display,
        keycode,
        X11Argument.press,
        X11Argument.noDelay,
      );
    }
    _bindings
      ..fakeKeyEvent(
        _display,
        stroke.keycode,
        X11Argument.press,
        X11Argument.noDelay,
      )
      ..fakeKeyEvent(
        _display,
        stroke.keycode,
        X11Argument.release,
        X11Argument.noDelay,
      );
    for (final keycode in modifierKeycodes.reversed) {
      _bindings.fakeKeyEvent(
        _display,
        keycode,
        X11Argument.release,
        X11Argument.noDelay,
      );
    }
    _bindings.sync(_display, X11Argument.keepEvents);
  }

  void _setCapsLock({required bool isOn}) => _bindings.lockModifiers(
    _display,
    _coreKeyboard,
    _capsLockMask,
    isOn ? _capsLockMask : 0,
  );

  int _keysymOf(int rune) {
    if (rune == _lineFeed) return _returnKeysym;
    if (rune == _tab) return _tabKeysym;
    if (rune <= _lastLatin1Rune) return rune;
    return _unicodeKeysymFlag | rune;
  }
}
