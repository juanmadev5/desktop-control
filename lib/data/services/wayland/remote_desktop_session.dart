import 'dart:async';
import 'dart:convert';

import 'package:dbus/dbus.dart';

import '../../../domain/models/control_exception.dart';
import '../secure_storage/secure_storage_service.dart';
import 'desktop_portal.dart';
import 'keyboard_layout.dart';

/// Simulated keyboard and mouse. Every method throws a [ControlException] with
/// its `failureCode` when the desktop does not allow it.
abstract interface class RemoteDesktopSession {
  Future<void> movePointer(
    int deltaX,
    int deltaY,
    ControlErrorCode failureCode,
  );

  /// Presses and releases the button the kernel calls [button].
  Future<void> clickButton(int button, ControlErrorCode failureCode);

  /// Turns the wheel, positive towards the bottom of the page.
  Future<void> turnWheel(int notches, ControlErrorCode failureCode);

  /// Presses the keys of [chord] in order and releases them in reverse.
  Future<void> pressChord(KeyChord chord, ControlErrorCode failureCode);

  /// Puts [text] in the clipboard and presses [pasteChord]. Completes once it
  /// has been read, or when nothing asked for it.
  Future<void> pasteText(
    String text,
    KeyChord pasteChord,
    ControlErrorCode failureCode,
  );
}

class _OpenSession {
  _OpenSession(this.handle);

  final DBusObjectPath handle;
  final List<StreamSubscription<DBusSignal>> subscriptions = [];
  bool hasClipboard = false;
  String clipboardText = '';
  Completer<void>? clipboardRead;
}

class _RequestDeniedException implements Exception {
  const _RequestDeniedException(this.method);

  final String method;

  @override
  String toString() => '$method was not allowed';
}

/// Uses the remote desktop portal. The desktop asks for permission on its own
/// screen the first time, and the token it gives back avoids asking again.
class PortalRemoteDesktopSession implements RemoteDesktopSession {
  PortalRemoteDesktopSession(this._portal, this._secureStorage);

  static const String _restoreTokenKey = 'remote_desktop_restore_token';
  static const String _portalInterface = 'org.freedesktop.portal.RemoteDesktop';
  static const String _clipboardInterface = 'org.freedesktop.portal.Clipboard';
  static const String _requestInterface = 'org.freedesktop.portal.Request';
  static const String _sessionInterface = 'org.freedesktop.portal.Session';
  static const String _requestRoot = '${DesktopPortal.objectPath}/request';
  static const String _tokenPrefix = 'desktop_control';

  static const int _keyboardAndPointer = 1 | 2;
  static const int _persistUntilRevoked = 2;
  static const int _responseSuccess = 0;
  static const int _released = 0;
  static const int _pressed = 1;
  static const int _verticalAxis = 0;
  static const int _leftShiftKey = 42;
  static const List<String> _textMimeTypes = [
    'text/plain;charset=utf-8',
    'text/plain',
    'UTF8_STRING',
  ];
  static const Duration _clipboardReadTimeout = Duration(seconds: 1);

  // Some programs ask for the text more than once before inserting it.
  static const Duration _clipboardSettleDelay = Duration(milliseconds: 150);

  static const Duration _deviceWakeDelay = Duration(milliseconds: 200);

  // Otherwise every movement of the finger would ask again after a refusal.
  static const Duration _denialPause = Duration(seconds: 30);

  final DesktopPortal _portal;
  final SecureStorageService _secureStorage;

  Future<_OpenSession>? _opening;
  DateTime? _deniedAt;
  int _requestCount = 0;

  @override
  Future<void> movePointer(
    int deltaX,
    int deltaY,
    ControlErrorCode failureCode,
  ) => _use(failureCode, (session) => _movePointer(session, deltaX, deltaY));

  @override
  Future<void> clickButton(int button, ControlErrorCode failureCode) =>
      _use(failureCode, (session) async {
        for (final state in const [_pressed, _released]) {
          await _notify(session, 'NotifyPointerButton', [
            DBusInt32(button),
            DBusUint32(state),
          ]);
        }
      });

  @override
  Future<void> turnWheel(int notches, ControlErrorCode failureCode) => _use(
    failureCode,
    (session) => _notify(session, 'NotifyPointerAxisDiscrete', [
      const DBusUint32(_verticalAxis),
      DBusInt32(notches),
    ]),
  );

  @override
  Future<void> pressChord(KeyChord chord, ControlErrorCode failureCode) =>
      _use(failureCode, (session) => _pressChord(session, chord));

  @override
  Future<void> pasteText(
    String text,
    KeyChord pasteChord,
    ControlErrorCode failureCode,
  ) => _use(failureCode, (session) async {
    if (!session.hasClipboard) {
      throw ControlException(
        failureCode,
        'The layout lacks some characters and the clipboard is not available',
      );
    }
    session.clipboardText = text;
    await _portal.call(_clipboardInterface, 'SetSelection', [
      session.handle,
      DBusDict.stringVariant({'mime_types': DBusArray.string(_textMimeTypes)}),
    ]);
    final clipboardRead = session.clipboardRead = Completer<void>();
    await _pressChord(session, pasteChord);
    await clipboardRead.future.timeout(_clipboardReadTimeout, onTimeout: () {});
    await Future<void>.delayed(_clipboardSettleDelay);
  });

  Future<void> _movePointer(_OpenSession session, int deltaX, int deltaY) =>
      _notify(session, 'NotifyPointerMotion', [
        DBusDouble(deltaX.toDouble()),
        DBusDouble(deltaY.toDouble()),
      ]);

  Future<void> _pressChord(_OpenSession session, KeyChord chord) async {
    for (final keycode in chord) {
      await _notifyKey(session, keycode, _pressed);
    }
    for (final keycode in chord.reversed) {
      await _notifyKey(session, keycode, _released);
    }
  }

  Future<void> _notifyKey(_OpenSession session, int keycode, int state) =>
      _notify(session, 'NotifyKeyboardKeycode', [
        DBusInt32(keycode),
        DBusUint32(state),
      ]);

  Future<void> _notify(
    _OpenSession session,
    String method,
    List<DBusValue> values,
  ) => _portal.call(_portalInterface, method, [
    session.handle,
    _noOptions,
    ...values,
  ]);

  /// Runs [action] in the session, opening it first when there is none. A
  /// session that fails is closed, so that the next use opens another.
  Future<void> _use(
    ControlErrorCode failureCode,
    Future<void> Function(_OpenSession session) action,
  ) async {
    final deniedAt = _deniedAt;
    if (deniedAt != null &&
        DateTime.now().difference(deniedAt) < _denialPause) {
      throw ControlException(failureCode, 'Remote control was not allowed');
    }
    final opening = _opening ??= _open();
    try {
      final session = await opening;
      try {
        await action(session);
      } on DBusMethodResponseException {
        await _close(session);
        rethrow;
      }
    } on _RequestDeniedException catch (exception) {
      _deniedAt = DateTime.now();
      _forget(opening);
      throw ControlException(failureCode, '$exception');
    } on DBusMethodResponseException catch (exception) {
      _forget(opening);
      throw ControlException(
        failureCode,
        'The remote desktop portal failed: $exception',
      );
    } on DBusClosedException {
      _forget(opening);
      throw ControlException(failureCode, 'The session bus is closed');
    }
  }

  void _forget(Future<_OpenSession> opening) {
    if (identical(_opening, opening)) _opening = null;
  }

  Future<_OpenSession> _open() async {
    await _portal.identify();
    final responses = StreamController<DBusSignal>.broadcast();
    final responseSubscription = _portal.listen(
      _requestInterface,
      'Response',
      responses.add,
    );
    await _portal.settle();
    _OpenSession? session;
    try {
      final created = await _request(
        responses.stream,
        _portalInterface,
        'CreateSession',
        const [],
        {'session_handle_token': DBusString(_nextToken())},
      );
      session = _OpenSession(
        DBusObjectPath(created['session_handle']!.asString()),
      );
      _followSession(session);
      await _selectDevices(session, responses.stream);
      await _requestClipboard(session);
      await _start(session, responses.stream);
      await _wakeDevices(session);
      return session;
    } on Exception {
      if (session != null) await _close(session);
      rethrow;
    } finally {
      await responseSubscription.cancel();
      await responses.close();
    }
  }

  void _followSession(_OpenSession session) {
    final closings = _portal.listen(_sessionInterface, 'Closed', (signal) {
      if (signal.path != session.handle) return;
      _opening = null;
      unawaited(_cancelSubscriptions(session));
    });
    final transfers = _portal.listen(_clipboardInterface, 'SelectionTransfer', (
      signal,
    ) {
      if (signal.values
          case [
            final DBusObjectPath handle,
            DBusString(),
            final DBusUint32 serial,
          ]
          when handle == session.handle) {
        unawaited(_sendClipboard(session, serial));
      }
    });
    session.subscriptions.addAll([closings, transfers]);
  }

  Future<void> _selectDevices(
    _OpenSession session,
    Stream<DBusSignal> responses,
  ) async {
    final restoreToken = await _readRestoreToken();
    await _request(
      responses,
      _portalInterface,
      'SelectDevices',
      [session.handle],
      {
        'types': const DBusUint32(_keyboardAndPointer),
        'persist_mode': const DBusUint32(_persistUntilRevoked),
        if (restoreToken != null) 'restore_token': DBusString(restoreToken),
      },
    );
  }

  /// The clipboard is only needed for what the layout cannot write.
  Future<void> _requestClipboard(_OpenSession session) async {
    try {
      await _portal.call(_clipboardInterface, 'RequestClipboard', [
        session.handle,
        _noOptions,
      ]);
    } on DBusMethodResponseException {
      return;
    }
  }

  Future<void> _start(
    _OpenSession session,
    Stream<DBusSignal> responses,
  ) async {
    const method = 'Start';
    const noParentWindow = DBusString('');
    final started = await _request(responses, _portalInterface, method, [
      session.handle,
      noParentWindow,
    ], {});
    final devices = started['devices']?.asUint32() ?? 0;
    if (devices & _keyboardAndPointer != _keyboardAndPointer) {
      throw const _RequestDeniedException(method);
    }
    session.hasClipboard = started['clipboard_enabled']?.asBoolean() ?? false;
    final restoreToken = started['restore_token']?.asString();
    if (restoreToken != null) await _writeRestoreToken(restoreToken);
  }

  /// The desktop adds the simulated devices when they are first used, and
  /// programs lose what arrives before they know about them.
  Future<void> _wakeDevices(_OpenSession session) async {
    await _pressChord(session, const [_leftShiftKey]);
    await _movePointer(session, 1, 0);
    await _movePointer(session, -1, 0);
    await Future<void>.delayed(_deviceWakeDelay);
  }

  /// Calls a [method] whose result arrives later, in a signal.
  Future<Map<String, DBusValue>> _request(
    Stream<DBusSignal> responses,
    String interface,
    String method,
    List<DBusValue> values,
    Map<String, DBusValue> options,
  ) async {
    final token = _nextToken();
    final sender = _portal.senderName.substring(1).replaceAll('.', '_');
    final requestPath = DBusObjectPath('$_requestRoot/$sender/$token');
    final response = responses.firstWhere(
      (signal) => signal.path == requestPath,
    );
    try {
      await _portal.call(interface, method, [
        ...values,
        DBusDict.stringVariant({...options, 'handle_token': DBusString(token)}),
      ]);
    } on Exception {
      // Nobody will wait for the response any more.
      response.ignore();
      rethrow;
    }
    final [result, details] = (await response).values;
    if (result.asUint32() != _responseSuccess) {
      throw _RequestDeniedException(method);
    }
    return details.asStringVariantDict();
  }

  Future<void> _sendClipboard(_OpenSession session, DBusUint32 serial) async {
    var isSent = false;
    try {
      final response = await _portal.call(
        _clipboardInterface,
        'SelectionWrite',
        [session.handle, serial],
      );
      final file = response.values.single.asUnixFd().toFile();
      try {
        await file.writeFrom(utf8.encode(session.clipboardText));
        isSent = true;
      } finally {
        await file.close();
      }
    } on Exception {
      // Whoever asked for the text closed its end: it is told below.
      isSent = false;
    }
    try {
      await _portal.call(_clipboardInterface, 'SelectionWriteDone', [
        session.handle,
        serial,
        DBusBoolean(isSent),
      ]);
    } on Exception {
      // The session is gone, and the next use finds out by itself.
      return;
    }
    final clipboardRead = session.clipboardRead;
    if (clipboardRead != null && !clipboardRead.isCompleted) {
      clipboardRead.complete();
    }
  }

  Future<void> _close(_OpenSession session) async {
    await _cancelSubscriptions(session);
    try {
      await _portal.call(
        _sessionInterface,
        'Close',
        const [],
        path: session.handle,
      );
    } on Exception {
      // It was already closed.
      return;
    }
  }

  Future<void> _cancelSubscriptions(_OpenSession session) =>
      Future.wait(session.subscriptions.map((each) => each.cancel()));

  /// Without the token the desktop only has to ask for permission again.
  Future<String?> _readRestoreToken() async {
    try {
      return await _secureStorage.read(_restoreTokenKey);
    } on ControlException {
      return null;
    }
  }

  Future<void> _writeRestoreToken(String token) async {
    try {
      await _secureStorage.write(_restoreTokenKey, token);
    } on ControlException {
      return;
    }
  }

  String _nextToken() => '${_tokenPrefix}_${_requestCount++}';

  static final DBusDict _noOptions = DBusDict.stringVariant(const {});
}
