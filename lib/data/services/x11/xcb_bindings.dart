import 'dart:ffi';

import 'package:ffi/ffi.dart';

typedef XcbConnectionPointer = Pointer<Void>;

final class XcbCookie extends Struct {
  @UnsignedInt()
  external int sequence;
}

final class XcbScreenIterator extends Struct {
  /// Points to a screen, whose first field is its root window.
  external Pointer<Uint32> data;
  @Int()
  external int remaining;
  @Int()
  external int index;
}

final class XcbAtomReply extends Struct {
  @Uint8()
  external int responseType;
  @Uint8()
  external int padding;
  @Uint16()
  external int sequence;
  @Uint32()
  external int length;
  @Uint32()
  external int atom;
}

final class XcbClientMessage extends Struct {
  @Uint8()
  external int responseType;
  @Uint8()
  external int format;
  @Uint16()
  external int sequence;
  @Uint32()
  external int window;
  @Uint32()
  external int type;
  @Array(5)
  external Array<Uint32> data;
}

/// Minimal bindings to the libxcb functions used to look at other programs'
/// windows. Xlib ends the process when one of them closes in the meantime,
/// while XCB just returns no reply.
class XcbBindings {
  XcbBindings() : _xcb = DynamicLibrary.open('libxcb.so.1');

  final DynamicLibrary _xcb;

  late final connect = _xcb
      .lookupFunction<
        XcbConnectionPointer Function(Pointer<Utf8>, Pointer<Int>),
        XcbConnectionPointer Function(Pointer<Utf8>, Pointer<Int>)
      >('xcb_connect');

  late final connectionHasError = _xcb
      .lookupFunction<
        Int Function(XcbConnectionPointer),
        int Function(XcbConnectionPointer)
      >('xcb_connection_has_error');

  late final disconnect = _xcb
      .lookupFunction<
        Void Function(XcbConnectionPointer),
        void Function(XcbConnectionPointer)
      >('xcb_disconnect');

  late final flush = _xcb
      .lookupFunction<
        Int Function(XcbConnectionPointer),
        int Function(XcbConnectionPointer)
      >('xcb_flush');

  late final getSetup = _xcb
      .lookupFunction<
        Pointer<Void> Function(XcbConnectionPointer),
        Pointer<Void> Function(XcbConnectionPointer)
      >('xcb_get_setup');

  late final setupRootsIterator = _xcb
      .lookupFunction<
        XcbScreenIterator Function(Pointer<Void>),
        XcbScreenIterator Function(Pointer<Void>)
      >('xcb_setup_roots_iterator');

  late final internAtom = _xcb
      .lookupFunction<
        XcbCookie Function(XcbConnectionPointer, Uint8, Uint16, Pointer<Utf8>),
        XcbCookie Function(XcbConnectionPointer, int, int, Pointer<Utf8>)
      >('xcb_intern_atom');

  late final internAtomReply = _xcb
      .lookupFunction<
        Pointer<XcbAtomReply> Function(
          XcbConnectionPointer,
          XcbCookie,
          Pointer<Void>,
        ),
        Pointer<XcbAtomReply> Function(
          XcbConnectionPointer,
          XcbCookie,
          Pointer<Void>,
        )
      >('xcb_intern_atom_reply');

  late final getProperty = _xcb
      .lookupFunction<
        XcbCookie Function(
          XcbConnectionPointer,
          Uint8,
          Uint32,
          Uint32,
          Uint32,
          Uint32,
          Uint32,
        ),
        XcbCookie Function(XcbConnectionPointer, int, int, int, int, int, int)
      >('xcb_get_property');

  late final getPropertyReply = _xcb
      .lookupFunction<
        Pointer<Void> Function(XcbConnectionPointer, XcbCookie, Pointer<Void>),
        Pointer<Void> Function(XcbConnectionPointer, XcbCookie, Pointer<Void>)
      >('xcb_get_property_reply');

  late final getPropertyValue = _xcb
      .lookupFunction<
        Pointer<Uint8> Function(Pointer<Void>),
        Pointer<Uint8> Function(Pointer<Void>)
      >('xcb_get_property_value');

  late final getPropertyValueLength = _xcb
      .lookupFunction<Int Function(Pointer<Void>), int Function(Pointer<Void>)>(
        'xcb_get_property_value_length',
      );

  late final sendEvent = _xcb
      .lookupFunction<
        XcbCookie Function(
          XcbConnectionPointer,
          Uint8,
          Uint32,
          Uint32,
          Pointer<XcbClientMessage>,
        ),
        XcbCookie Function(
          XcbConnectionPointer,
          int,
          int,
          int,
          Pointer<XcbClientMessage>,
        )
      >('xcb_send_event');
}
