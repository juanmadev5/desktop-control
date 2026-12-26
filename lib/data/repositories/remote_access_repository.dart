import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../core/app_logger.dart';
import '../../core/secure_random.dart';
import '../../domain/models/control_exception.dart';
import '../../domain/models/device_credential.dart';
import '../../domain/models/host_identity.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/pairing_offer.dart';
import '../../domain/models/remote_request_handler.dart';
import '../models/command_reply.dart';
import '../models/control_api.dart';
import '../models/pairing_link_codec.dart';
import '../models/remote_command_codec.dart';
import '../services/network/network_address_service.dart';

abstract interface class RemoteAccessRepository {
  Set<String> get connectedDeviceIds;

  Stream<Set<String>> get connectedDeviceIdsChanges;

  Future<void> start(HostIdentity identity, RemoteRequestHandler handler);

  /// Describes how phones currently reach this computer.
  Future<HostEndpoint> readEndpoint();

  /// Builds the link a phone scans to reach and trust this computer.
  Future<String> createPairingLink(PairingCode code);

  Future<void> disconnect(String deviceId);

  Future<void> stop();
}

/// Serves paired devices over TLS on the local network.
class LanRemoteAccessRepository implements RemoteAccessRepository {
  LanRemoteAccessRepository(
    this._logger,
    this._networkAddressService, {
    this.port = ControlApi.defaultPort,
  });

  static const int _maxPairingBodyLength = 4096;
  static const int _maxCorrelationIdLength = 64;
  static const int _correlationIdByteLength = 12;
  static const Duration _bodyTimeout = Duration(seconds: 5);
  static const Duration _idleTimeout = Duration(seconds: 10);

  final AppLogger _logger;
  final NetworkAddressService _networkAddressService;
  final int port;
  final _changes = StreamController<Set<String>>.broadcast();
  final Map<WebSocket, String> _deviceIdBySocket = {};
  HttpServer? _server;
  String? _fingerprint;

  @override
  Set<String> get connectedDeviceIds => _deviceIdBySocket.values.toSet();

  @override
  Stream<Set<String>> get connectedDeviceIdsChanges => _changes.stream;

  @override
  Future<void> start(
    HostIdentity identity,
    RemoteRequestHandler handler,
  ) async {
    final HttpServer server;
    try {
      final context = SecurityContext()
        ..useCertificateChainBytes(utf8.encode(identity.certificatePem))
        ..usePrivateKeyBytes(utf8.encode(identity.privateKeyPem));
      server = await HttpServer.bindSecure(
        InternetAddress.anyIPv4,
        port,
        context,
      );
    } on IOException {
      throw ControlException(
        ControlErrorCode.serverStartFailed,
        'Port $port could not be opened',
      );
    }
    server
      ..idleTimeout = _idleTimeout
      ..listen(
        (request) => unawaited(_handleRequest(request, handler)),
        onError: (Object error) =>
            _logger.debug('connection_rejected', {'reason': '$error'}),
      );
    _server = server;
    _fingerprint = identity.fingerprint;
    _logger.info('server_started', {'port': server.port});
  }

  @override
  Future<HostEndpoint> readEndpoint() async {
    final server = _server;
    final fingerprint = _fingerprint;
    if (server == null || fingerprint == null) {
      throw const ControlException(
        ControlErrorCode.serverStartFailed,
        'The server is not running',
      );
    }
    final addresses = await _networkAddressService.localAddresses();
    return HostEndpoint(
      name: _networkAddressService.hostName,
      addresses: addresses.take(PairingLinkCodec.maxAddresses).toList(),
      port: server.port,
      fingerprint: fingerprint,
    );
  }

  @override
  Future<String> createPairingLink(PairingCode code) async {
    final endpoint = await readEndpoint();
    if (endpoint.addresses.isEmpty) {
      throw const ControlException(
        ControlErrorCode.networkUnavailable,
        'The computer has no local network address',
      );
    }
    return PairingLinkCodec.encode(
      PairingOffer(endpoint: endpoint, code: code.value),
    );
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
  ) async {
    final correlationId = _correlationIdOf(request);
    request.response.headers.set(ControlApi.correlationIdHeader, correlationId);
    try {
      switch ((request.method, request.uri.path)) {
        case ('POST', ControlApi.pairingPath):
          await _pair(request, handler, correlationId);
        case ('GET', ControlApi.controlPath):
          await _control(request, handler, correlationId);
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
        'request_failed correlationId=$correlationId',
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
    String correlationId,
  ) async {
    final device = handler.authenticate(_credentialOf(request));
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
        final reply = await _replyTo(message, device.id, handler);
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

  Future<CommandReply?> _replyTo(
    Object? message,
    String deviceId,
    RemoteRequestHandler handler,
  ) async {
    final envelope = _parseEnvelope(message);
    final requestId = envelope?[ControlApi.requestIdKey];
    if (envelope == null || requestId is! int) return null;
    try {
      final command = RemoteCommandCodec.decode(
        envelope[ControlApi.commandKey],
      );
      return CommandReply(
        requestId: requestId,
        volume: await handler.execute(deviceId, command),
      );
    } on ControlException catch (exception) {
      _logger.warning('command_rejected', {
        'deviceId': deviceId,
        'code': exception.code.name,
        'reason': exception.message,
      });
      return CommandReply(requestId: requestId, error: exception.code);
    } on Exception catch (exception, stackTrace) {
      _logger.error('command_failed', error: exception, stackTrace: stackTrace);
      return CommandReply(
        requestId: requestId,
        error: ControlErrorCode.unexpected,
      );
    }
  }

  Map<String, Object?>? _parseEnvelope(Object? message) {
    if (message is! String) return null;
    try {
      final decoded = jsonDecode(message);
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  DeviceCredential _credentialOf(HttpRequest request) {
    final header = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
    final parts = header.startsWith(ControlApi.bearerPrefix)
        ? header
              .substring(ControlApi.bearerPrefix.length)
              .split(ControlApi.credentialSeparator)
        : const <String>[];
    if (parts case [final deviceId, final token]) {
      return DeviceCredential(deviceId: deviceId, token: token);
    }
    throw const ControlException(
      ControlErrorCode.unauthorized,
      'The request carries no valid credential',
    );
  }

  String _correlationIdOf(HttpRequest request) {
    final received = request.headers[ControlApi.correlationIdHeader]?.first;
    final isUsable =
        received != null &&
        received.length <= _maxCorrelationIdLength &&
        RegExp(r'^[\w-]+$').hasMatch(received);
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
}
