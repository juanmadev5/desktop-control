import 'dart:ffi';

import 'package:ffi/ffi.dart';

typedef XkbPointer = Pointer<Void>;

final class XkbRuleNames extends Struct {
  external Pointer<Utf8> rules;
  external Pointer<Utf8> model;
  external Pointer<Utf8> layout;
  external Pointer<Utf8> variant;
  external Pointer<Utf8> options;
}

/// The part of libxkbcommon that describes a keyboard layout. GTK needs the
/// library on Wayland, so it is always installed.
class XkbBindings {
  /// Throws an [ArgumentError] when the library is missing or too old.
  XkbBindings() : _library = DynamicLibrary.open('libxkbcommon.so.0');

  final DynamicLibrary _library;

  late final XkbPointer Function(int flags) newContext = _library
      .lookupFunction<XkbPointer Function(Int), XkbPointer Function(int)>(
        'xkb_context_new',
      );

  late final void Function(XkbPointer context) freeContext = _library
      .lookupFunction<Void Function(XkbPointer), void Function(XkbPointer)>(
        'xkb_context_unref',
      );

  late final XkbPointer Function(
    XkbPointer context,
    Pointer<XkbRuleNames> names,
    int flags,
  )
  newKeymap = _library
      .lookupFunction<
        XkbPointer Function(XkbPointer, Pointer<XkbRuleNames>, Int),
        XkbPointer Function(XkbPointer, Pointer<XkbRuleNames>, int)
      >('xkb_keymap_new_from_names');

  late final void Function(XkbPointer keymap) freeKeymap = _library
      .lookupFunction<Void Function(XkbPointer), void Function(XkbPointer)>(
        'xkb_keymap_unref',
      );

  late final int Function(XkbPointer keymap) firstKeycode = _library
      .lookupFunction<Uint32 Function(XkbPointer), int Function(XkbPointer)>(
        'xkb_keymap_min_keycode',
      );

  late final int Function(XkbPointer keymap) lastKeycode = _library
      .lookupFunction<Uint32 Function(XkbPointer), int Function(XkbPointer)>(
        'xkb_keymap_max_keycode',
      );

  late final int Function(XkbPointer keymap, int keycode, int layout)
  levelCount = _library
      .lookupFunction<
        Uint32 Function(XkbPointer, Uint32, Uint32),
        int Function(XkbPointer, int, int)
      >('xkb_keymap_num_levels_for_key');

  late final int Function(
    XkbPointer keymap,
    int keycode,
    int layout,
    int level,
    Pointer<Pointer<Uint32>> keysyms,
  )
  keysymsByLevel = _library
      .lookupFunction<
        Int Function(
          XkbPointer,
          Uint32,
          Uint32,
          Uint32,
          Pointer<Pointer<Uint32>>,
        ),
        int Function(XkbPointer, int, int, int, Pointer<Pointer<Uint32>>)
      >('xkb_keymap_key_get_syms_by_level');

  late final int Function(
    XkbPointer keymap,
    int keycode,
    int layout,
    int level,
    Pointer<Uint32> masks,
    int maxMasks,
  )
  modifiersForLevel = _library
      .lookupFunction<
        Size Function(
          XkbPointer,
          Uint32,
          Uint32,
          Uint32,
          Pointer<Uint32>,
          Size,
        ),
        int Function(XkbPointer, int, int, int, Pointer<Uint32>, int)
      >('xkb_keymap_key_get_mods_for_level');

  late final int Function(int keysym) keysymToRune = _library
      .lookupFunction<Uint32 Function(Uint32), int Function(int)>(
        'xkb_keysym_to_utf32',
      );

  late final XkbPointer Function(
    XkbPointer context,
    Pointer<Utf8> locale,
    int flags,
  )
  newComposeTable = _library
      .lookupFunction<
        XkbPointer Function(XkbPointer, Pointer<Utf8>, Int),
        XkbPointer Function(XkbPointer, Pointer<Utf8>, int)
      >('xkb_compose_table_new_from_locale');

  late final void Function(XkbPointer table) freeComposeTable = _library
      .lookupFunction<Void Function(XkbPointer), void Function(XkbPointer)>(
        'xkb_compose_table_unref',
      );

  late final XkbPointer Function(XkbPointer table) newComposeIterator = _library
      .lookupFunction<
        XkbPointer Function(XkbPointer),
        XkbPointer Function(XkbPointer)
      >('xkb_compose_table_iterator_new');

  late final XkbPointer Function(XkbPointer iterator) nextComposeEntry =
      _library.lookupFunction<
        XkbPointer Function(XkbPointer),
        XkbPointer Function(XkbPointer)
      >('xkb_compose_table_iterator_next');

  late final void Function(XkbPointer iterator) freeComposeIterator = _library
      .lookupFunction<Void Function(XkbPointer), void Function(XkbPointer)>(
        'xkb_compose_table_iterator_free',
      );

  late final Pointer<Uint32> Function(XkbPointer entry, Pointer<Size> length)
  composeSequence = _library
      .lookupFunction<
        Pointer<Uint32> Function(XkbPointer, Pointer<Size>),
        Pointer<Uint32> Function(XkbPointer, Pointer<Size>)
      >('xkb_compose_table_entry_sequence');

  late final int Function(XkbPointer entry) composeResult = _library
      .lookupFunction<Uint32 Function(XkbPointer), int Function(XkbPointer)>(
        'xkb_compose_table_entry_keysym',
      );
}
