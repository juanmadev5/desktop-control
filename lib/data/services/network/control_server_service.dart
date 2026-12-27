import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../../core/app_logger.dart';
import '../../../core/secure_random.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/host_identity.dart';
import '../../../domain/models/remote_request_handler.dart';
import '../../models/bearer_credential.dart';
import '../../models/command_reply.dart';
import '../../models/control_api.dart';

/// Answers a message of a connected device, or returns null when it is not
/// valid and the connection has to be closed.
typedef MessageResponder = Future<CommandReply?> Function(
  String deviceId,
  Object? message,
);

abstract interface class ControlServerService {
  /// The port it listens on, null while it is stopped.
  int? get port;

  Set<String> get connectedDeviceIds;

  Stream<Set<String>> get connectedDeviceIdsChanges;

  Future<void> start(
    HostIdentity identity,
    RemoteRequestHandler handler,
    MessageResponder respond,
  );

  Future<void> disconnect(String deviceId);

  Future<void> stop();
}

/// Accepts pairing requests and control connections over TLS on every local
/// network interface.
class TlsControlServerService implements ControlServerService {
  TlsControlServerService(
    this._logger, {
    this.requestedPort = ControlApi.defaultPort,
  });

  static const String _pairingMethod = 'POST';
  static const String _controlMethod = 'GET';
  static const int _maxPairingBodyLength = 4096;
  static const int _maxCorrelationIdLength = 64;
  static const int _correlationIdByteLength = 12;
  static const Duration _bodyTimeout = Duration(seconds: 5);
  static const Duration _idleTimeout = Duration(seconds: 10);
  static final RegExp _correlationIdPattern = RegExp(r'^[\w-]+$');

  final AppLogger _logger;
  final int requestedPort;
  final _changes = StreamController<Set<String>>.broadcast();
  final Map<WebSocket, String> _deviceIdBySocket = {};
  HttpServer? _server;

  @override
  int? get port => _server?.port;

  @override
  Set<String> get connectedDeviceIds => _deviceIdBySocket.values.toSet();

  @override
  Stream<Set<String>> get connectedDeviceIdsChanges => _changes.stream;

  @override
  Future<void> start(
    HostIdentity identity,
    RemoteRequestHandler handler,
    MessageResponder respond,
  ) async {
    final HttpServer server;
    try {
      final context = SecurityContext()
        ..useCertificateChainBytes(utf8.encode(identity.certificatePem))
        ..usePrivateKeyBytes(utf8.encode(identity.privateKeyPem));
      server = await HttpServer.bindSecure(
        InternetAddress.anyIPv4,
        requestedPort,
        context,
      );
    } on IOException {
      throw ControlException(
        ControlErrorCode.serverStartFailed,
        'Port $requestedPort could not be opened',
      );
    }
    server
      ..idleTimeout = _idleTimeout
      ..listen(
        (request) => unawaited(_handleRequest(request, handler, respond)),
        onError: (Object error) =>
            _logger.debug('connection_rejected', {'reason': '$error'}),
      );
    _server = server;
    _logger.info('server_started', {'port': server.port});
  }

  @override
  Future<void> disconnect(String deviceId) => Future.wait([
    for (final MapEntry(key: socket, value: connectedId)
        in _deviceIdBySocket.entries.toList())
      if (connectedId == deviceId)
        socket.close(WebSocketStatus.policyViolation),
  ]);

  @override
  Future<void> stop() async {
    await Future.wait([
      for (final socket in _deviceIdBySocket.keys.toList())
        socket.close(WebSocketStatus.goingAway),
    ]);
    await _server?.close(force: true);
    _server = null;
  }

  Future<void> _handleRequest(
    HttpRequest request,
    RemoteRequestHandler handler,
    MessageResponder respond,
  ) async {
    final correlationId = _correlationIdOf(request);
    request.response.headers.set(ControlApi.correlationIdHeader, correlationId);
    try {
      switch ((request.method, request.uri.path)) {
        case (_pairingMethod, ControlApi.pairingPath):
          await _pair(request, handler, correlationId);
        case (_controlMethod, ControlApi.controlPath):
          await _control(request, handler, respond, correlationId);
        default:
          await _reject(request, HttpStatus.notFound);
      }
    } on ControlException catch (exception) {
      _logger.warning('request_rejected', {
        'correlationId': correlationId,
        'code': exception.code.name,
      });
      await _reject(request, _statusOf(exception.code), exception.code);
    } on Exception catch (exception, stackTrace) {
      _logger.error(
        'request_failed',
        fields: {'correlationId': correlationId},
        error: exception,
        stackTrace: stackTrace,
      );
      await _reject(
        request,
        HttpStatus.internalServerError,
        ControlErrorCode.unexpected,
      );
    }
  }

  Future<void> _pair(
    HttpRequest request,
    RemoteRequestHandler handler,
    String correlationId,
  ) async {
    final body = await _readPairingBody(request);
    final code = body[ControlApi.codeKey];
    final deviceName = body[ControlApi.deviceNameKey];
    if (code is! String || deviceName is! String) throw _malformedRequest;
    final credential = await handler.pair(code: code, deviceName: deviceName);
    _logger.info('device_paired', {
      'correlationId': correlationId,
      'deviceId': credential.deviceId,
    });
    request.response
      ..statusCode = HttpStatus.created
      ..headers.contentType = ContentType.json
      ..write(
        jsonEncode({
          ControlApi.deviceIdKey: credential.deviceId,
          ControlApi.tokenKey: credential.token,
        }),
      );
    await request.response.close();
  }

  Future<Map<String, Object?>> _readPairingBody(HttpRequest request) async {
    final body = BytesBuilder(copy: false);
    try {
      await for (final chunk in request.timeout(_bodyTimeout)) {
        body.add(chunk);
        if (body.length > _maxPairingBodyLength) throw _malformedRequest;
      }
      final decoded = jsonDecode(utf8.decode(body.takeBytes()));
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      throw _malformedRequest;
    } on TimeoutException {
      throw _malformedRequest;
    }
    throw _malformedRequest;
  }

  Future<void> _control(
    HttpRequest request,
    RemoteRequestHandler handler,
    MessageResponder respond,
    String correlationId,
  ) async {
    final credential = BearerCredential.tryParse(
      request.headers.value(HttpHeaders.authorizationHeader),
    );
    if (credential == null) throw _missingCredential;
    final device = handler.authenticate(credential);
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      throw _malformedRequest;
    }
    final socket = await WebSocketTransformer.upgrade(request);
    socket.pingInterval = ControlApi.keepAliveInterval;
    _deviceIdBySocket[socket] = device.id;
    _changes.add(connectedDeviceIds);
    _logger.info('device_connected', {
      'correlationId': correlationId,
      'deviceId': device.id,
    });
    try {
      await for (final message in socket) {
        final reply = await respond(device.id, message);
        if (reply == null) {
          await socket.close(WebSocketStatus.unsupportedData);
          break;
        }
        socket.add(jsonEncode(reply.toJson()));
      }
    } on Exception catch (exception) {
      _logger.warning('connection_lost', {
        'correlationId': correlationId,
        'reason': '$exception',
      });
    } finally {
      _deviceIdBySocket.remove(socket);
      _changes.add(connectedDeviceIds);
    }
  }

  String _correlationIdOf(HttpRequest request) {
    final received = request.headers[ControlApi.correlationIdHeader]?.first;
    final isUsable =
        received != null &&
        received.length <= _maxCorrelationIdLength &&
        _correlationIdPattern.hasMatch(received);
    if (isUsable) return received;
    return SecureRandom.token(_correlationIdByteLength);
  }

  Future<void> _reject(
    HttpRequest request,
    int statusCode, [
    ControlErrorCode? code,
  ]) async {
    try {
      request.response
        ..statusCode = statusCode
        ..headers.contentType = ContentType.json
        ..persistentConnection = false
        ..write(jsonEncode({ControlApi.errorKey: ?code?.name}));
      await request.response.close();
    } on Exception catch (exception) {
      _logger.debug('response_not_delivered', {'reason': '$exception'});
    } on StateError catch (error) {
      _logger.debug('response_not_delivered', {'reason': '$error'});
    }
  }

  int _statusOf(ControlErrorCode code) => switch (code) {
    ControlErrorCode.unauthorized => HttpStatus.unauthorized,
    ControlErrorCode.pairingRejected => HttpStatus.forbidden,
    _ => HttpStatus.badRequest,
  };

  static const ControlException _malformedRequest = ControlException(
    ControlErrorCode.invalidCommand,
    'The request is malformed',
  );
  static const ControlException _missingCredential = ControlException(
    ControlErrorCode.unauthorized,
    'The request carries no valid credential',
  );
}
