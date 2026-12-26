import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../domain/models/control_exception.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/remote_command.dart';
import '../../domain/models/volume_state.dart';
import '../models/command_reply.dart';
import '../models/control_api.dart';
import '../models/remote_command_codec.dart';
import '../services/network/control_client_service.dart';

abstract interface class RemoteDesktopRepository {
  /// Emits each time an established connection ends unexpectedly.
  Stream<void> get connectionLosses;

  Future<void> connect(PairedHost host);

  Future<VolumeState?> send(RemoteCommand command);

  Future<void> disconnect();
}

class LanRemoteDesktopRepository implements RemoteDesktopRepository {
  LanRemoteDesktopRepository(this._client);

  // The computer runs commands in order, so any of them may have to wait for a
  // long text to be typed. A dead connection is detected by the keep-alive.
  static const Duration _replyTimeout = Duration(minutes: 2);

  final ControlClientService _client;
  final _losses = StreamController<void>.broadcast();
  final Map<int, Completer<CommandReply>> _pendingReplies = {};
  WebSocket? _socket;
  int _nextRequestId = 0;

  @override
  Stream<void> get connectionLosses => _losses.stream;

  @override
  Future<void> connect(PairedHost host) async {
    await disconnect();
    final socket = await _client.connect(host);
    _socket = socket;
    socket.listen(
      _receive,
      onError: (_) => _handleClosed(socket),
      onDone: () => _handleClosed(socket),
    );
  }

  @override
  Future<VolumeState?> send(RemoteCommand command) async {
    final socket = _socket;
    if (socket == null) throw _notConnected;
    final requestId = _nextRequestId++;
    final pendingReply = Completer<CommandReply>();
    _pendingReplies[requestId] = pendingReply;
    socket.add(
      jsonEncode({
        ControlApi.requestIdKey: requestId,
        ControlApi.commandKey: RemoteCommandCodec.encode(command),
      }),
    );
    try {
      final reply = await pendingReply.future.timeout(_replyTimeout);
      if (reply.error case final code?) {
        throw ControlException(code, 'The computer rejected the command');
      }
      return reply.volume;
    } on TimeoutException {
      throw _notConnected;
    } finally {
      _pendingReplies.remove(requestId);
    }
  }

  @override
  Future<void> disconnect() async {
    final socket = _socket;
    _socket = null;
    _failPendingReplies();
    await socket?.close(WebSocketStatus.normalClosure);
  }

  void _receive(Object? message) {
    if (message is! String) return;
    final CommandReply? reply;
    try {
      reply = CommandReply.tryParse(jsonDecode(message));
    } on FormatException {
      return;
    }
    if (reply == null) return;
    _pendingReplies.remove(reply.requestId)?.complete(reply);
  }

  void _handleClosed(WebSocket socket) {
    if (_socket != socket) return;
    _socket = null;
    _failPendingReplies();
    _losses.add(null);
  }

  void _failPendingReplies() {
    final interruptedReplies = _pendingReplies.values.toList();
    _pendingReplies.clear();
    for (final interruptedReply in interruptedReplies) {
      interruptedReply.completeError(_notConnected);
    }
  }

  static const ControlException _notConnected = ControlException(
    ControlErrorCode.notConnected,
    'There is no connection to the computer',
  );
}
