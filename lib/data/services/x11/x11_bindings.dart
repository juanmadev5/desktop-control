import 'dart:ffi';

import 'package:ffi/ffi.dart';

final class XkbState extends Struct {
  @Uint8()
  external int group;
  @Uint8()
  external int lockedGroup;
  @Uint16()
  external int baseGroup;
  @Uint16()
  external int latchedGroup;
  @Uint8()
  external int modifiers;
  @Uint8()
  external int baseModifiers;
  @Uint8()
  external int latchedModifiers;
  @Uint8()
  external int lockedModifiers;
  @Uint8()
  external int compatState;
  @Uint8()
  external int grabModifiers;
  @Uint8()
  external int compatGrabModifiers;
  @Uint8()
  external int lookupModifiers;
  @Uint8()
  external int compatLookupModifiers;
  @Uint16()
  external int pointerButtons;
}

typedef DisplayPointer = Pointer<Void>;

/// Values of the plain integers that Xlib and XTEST take.
abstract final class X11Argument {
  static const int press = 1;
  static const int release = 0;
  static const int noDelay = 0;

  /// Synchronizes without discarding the events that are waiting.
  static const int keepEvents = 0;
}

/// Minimal bindings to the libX11 and libXtst functions used to simulate input.
class X11Bindings {
  X11Bindings()
    : _x11 = DynamicLibrary.open('libX11.so.6'),
      _xtst = DynamicLibrary.open('libXtst.so.6');

  final DynamicLibrary _x11;
  final DynamicLibrary _xtst;

  late final openDisplay = _x11
      .lookupFunction<
        DisplayPointer Function(Pointer<Utf8>),
        DisplayPointer Function(Pointer<Utf8>)
      >('XOpenDisplay');

  late final closeDisplay = _x11
      .lookupFunction<
        Int Function(DisplayPointer),
        int Function(DisplayPointer)
      >('XCloseDisplay');

  late final displayKeycodes = _x11
      .lookupFunction<
        Int Function(DisplayPointer, Pointer<Int>, Pointer<Int>),
        int Function(DisplayPointer, Pointer<Int>, Pointer<Int>)
      >('XDisplayKeycodes');

  late final getKeyboardMapping = _x11
      .lookupFunction<
        Pointer<UnsignedLong> Function(
          DisplayPointer,
          UnsignedChar,
          Int,
          Pointer<Int>,
        ),
        Pointer<UnsignedLong> Function(DisplayPointer, int, int, Pointer<Int>)
      >('XGetKeyboardMapping');

  late final changeKeyboardMapping = _x11
      .lookupFunction<
        Int Function(DisplayPointer, Int, Int, Pointer<UnsignedLong>, Int),
        int Function(DisplayPointer, int, int, Pointer<UnsignedLong>, int)
      >('XChangeKeyboardMapping');

  late final free = _x11
      .lookupFunction<Int Function(Pointer<Void>), int Function(Pointer<Void>)>(
        'XFree',
      );

  late final sync = _x11
      .lookupFunction<
        Int Function(DisplayPointer, Int),
        int Function(DisplayPointer, int)
      >('XSync');

  late final getKeyboardState = _x11
      .lookupFunction<
        Int Function(DisplayPointer, UnsignedInt, Pointer<XkbState>),
        int Function(DisplayPointer, int, Pointer<XkbState>)
      >('XkbGetState');

  late final lookupKeysym = _x11
      .lookupFunction<
        Int Function(
          DisplayPointer,
          UnsignedChar,
          UnsignedInt,
          Pointer<UnsignedInt>,
          Pointer<UnsignedLong>,
        ),
        int Function(
          DisplayPointer,
          int,
          int,
          Pointer<UnsignedInt>,
          Pointer<UnsignedLong>,
        )
      >('XkbLookupKeySym');

  late final keysymToKeycode = _x11
      .lookupFunction<
        UnsignedChar Function(DisplayPointer, UnsignedLong),
        int Function(DisplayPointer, int)
      >('XKeysymToKeycode');

  late final lockModifiers = _x11
      .lookupFunction<
        Int Function(DisplayPointer, UnsignedInt, UnsignedInt, UnsignedInt),
        int Function(DisplayPointer, int, int, int)
      >('XkbLockModifiers');

  late final queryTestExtension = _xtst
      .lookupFunction<
        Int Function(
          DisplayPointer,
          Pointer<Int>,
          Pointer<Int>,
          Pointer<Int>,
          Pointer<Int>,
        ),
        int Function(
          DisplayPointer,
          Pointer<Int>,
          Pointer<Int>,
          Pointer<Int>,
          Pointer<Int>,
        )
      >('XTestQueryExtension');

  late final fakeRelativeMotion = _xtst
      .lookupFunction<
        Int Function(DisplayPointer, Int, Int, UnsignedLong),
        int Function(DisplayPointer, int, int, int)
      >('XTestFakeRelativeMotionEvent');

  late final fakeButtonEvent = _xtst
      .lookupFunction<
        Int Function(DisplayPointer, UnsignedInt, Int, UnsignedLong),
        int Function(DisplayPointer, int, int, int)
      >('XTestFakeButtonEvent');

  late final fakeKeyEvent = _xtst
      .lookupFunction<
        Int Function(DisplayPointer, UnsignedInt, Int, UnsignedLong),
        int Function(DisplayPointer, int, int, int)
      >('XTestFakeKeyEvent');
}
