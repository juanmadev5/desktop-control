import 'dart:convert';

import '../../core/app_logger.dart';
import '../../domain/models/control_exception.dart';
import '../../domain/models/host_identity.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/pairing_offer.dart';
import '../../domain/models/remote_request_handler.dart';
import '../models/command_reply.dart';
import '../models/control_api.dart';
import '../models/pairing_link_codec.dart';
import '../models/remote_command_codec.dart';
import '../services/network/control_server_service.dart';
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

/// Serves paired devices on the local network.
class LanRemoteAccessRepository implements RemoteAccessRepository {
  LanRemoteAccessRepository(
    this._logger,
    this._server,
    this._networkAddressService,
  );

  final AppLogger _logger;
  final ControlServerService _server;
  final NetworkAddressService _networkAddressService;
  String? _fingerprint;

  @override
  Set<String> get connectedDeviceIds => _server.connectedDeviceIds;

  @override
  Stream<Set<String>> get connectedDeviceIdsChanges =>
      _server.connectedDeviceIdsChanges;

  @override
  Future<void> start(
    HostIdentity identity,
    RemoteRequestHandler handler,
  ) async {
    await _server.start(
      identity,
      handler,
      (deviceId, message) => _replyTo(message, deviceId, handler),
    );
    _fingerprint = identity.fingerprint;
  }

  @override
  Future<HostEndpoint> readEndpoint() async {
    final port = _server.port;
    final fingerprint = _fingerprint;
    if (port == null || fingerprint == null) {
      throw const ControlException(
        ControlErrorCode.serverStartFailed,
        'The server is not running',
      );
    }
    final addresses = await _networkAddressService.localAddresses();
    return HostEndpoint(
      name: _networkAddressService.hostName,
      addresses: addresses.take(PairingLinkCodec.maxAddresses).toList(),
      port: port,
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
  Future<void> disconnect(String deviceId) => _server.disconnect(deviceId);

  @override
  Future<void> stop() => _server.stop();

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
      _logger.error(
        'command_failed',
        fields: {'deviceId': deviceId},
        error: exception,
        stackTrace: stackTrace,
      );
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
      if (decoded is Map<String, Object?>) return decoded;
    } on FormatException {
      return null;
    }
    return null;
  }
}
