import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import '../../../domain/models/control_exception.dart';
import 'xcb_bindings.dart';

/// Asks the window manager about the open windows, as defined by the Extended
/// Window Manager Hints that every X11 desktop follows.
class WindowManagerClient {
  WindowManagerClient._(this._xcb, this._connection, this._root);

  /// Throws a [ControlException] with [failureCode] when there is no X server.
  factory WindowManagerClient.open(ControlErrorCode failureCode) {
    final XcbBindings xcb;
    try {
      xcb = XcbBindings();
    } on ArgumentError {
      throw ControlException(failureCode, 'libxcb is not installed');
    }
    final connection = xcb.connect(nullptr, nullptr);
    if (xcb.connectionHasError(connection) != 0) {
      xcb.disconnect(connection);
      throw ControlException(failureCode, 'No X11 display is available');
    }
    final screens = xcb.setupRootsIterator(xcb.getSetup(connection));
    return WindowManagerClient._(xcb, connection, screens.data.value);
  }

  static const int _clientMessage = 33;
  static const int _longFormat = 32;
  static const int _bytesPerLong = 4;
  static const int _maxPropertyLongs = 4096;

  // Substructure notify and redirect: what window managers listen to.
  static const int _windowManagerEvents = 0x180000;

  // Requests from a pager are honored even against the focus stealing rules.
  static const int _pagerSource = 2;

  final XcbBindings _xcb;
  final XcbConnectionPointer _connection;
  final int _root;
  final Map<String, int> _atomByName = {};

  /// The window that receives the keyboard, or null when there is none.
  int? readActiveWindow() {
    final windows = _readLongs(_root, '_NET_ACTIVE_WINDOW');
    if (windows.isEmpty || windows.first == 0) return null;
    return windows.first;
  }

  /// Every window, the one at the front first.
  List<int> readWindows() =>
      _readLongs(_root, '_NET_CLIENT_LIST_STACKING').reversed.toList();

  /// The instance and class names that identify the program of [window].
  List<String> readClassNames(int window) => latin1
      .decode(_readProperty(window, 'WM_CLASS'))
      .split('\x00')
      .where((name) => name.isNotEmpty)
      .toList();

  String readTitle(int window) =>
      utf8.decode(_readProperty(window, '_NET_WM_NAME'), allowMalformed: true);

  bool isKeptAbove(int window) => _readLongs(
    window,
    '_NET_WM_STATE',
  ).contains(_atom('_NET_WM_STATE_ABOVE'));

  void requestActivation(int window) => using((arena) {
    final message = arena<XcbClientMessage>();
    message.ref
      ..responseType = _clientMessage
      ..format = _longFormat
      ..window = window
      ..type = _atom('_NET_ACTIVE_WINDOW')
      ..data[0] = _pagerSource;
    _xcb
      ..sendEvent(_connection, 0, _root, _windowManagerEvents, message)
      ..flush(_connection);
  });

  void close() => _xcb.disconnect(_connection);

  List<int> _readLongs(int window, String property) {
    final bytes = _readProperty(window, property);
    return Uint32List.sublistView(
      bytes,
      0,
      bytes.length - bytes.length % _bytesPerLong,
    );
  }

  Uint8List _readProperty(int window, String property) {
    final reply = _xcb.getPropertyReply(
      _connection,
      _xcb.getProperty(
        _connection,
        0,
        window,
        _atom(property),
        0,
        0,
        _maxPropertyLongs,
      ),
      nullptr,
    );
    if (reply == nullptr) return Uint8List(0);
    try {
      return Uint8List.fromList(
        _xcb
            .getPropertyValue(reply)
            .asTypedList(_xcb.getPropertyValueLength(reply)),
      );
    } finally {
      malloc.free(reply);
    }
  }

  int _atom(String name) => _atomByName.putIfAbsent(
    name,
    () => using((arena) {
      final reply = _xcb.internAtomReply(
        _connection,
        _xcb.internAtom(
          _connection,
          0,
          name.length,
          name.toNativeUtf8(allocator: arena),
        ),
        nullptr,
      );
      if (reply == nullptr) return 0;
      final atom = reply.ref.atom;
      malloc.free(reply);
      return atom;
    }),
  );
}
