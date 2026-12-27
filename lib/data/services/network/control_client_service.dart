import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/device_credential.dart';
import '../../../domain/models/paired_host.dart';
import '../../../domain/models/pairing_offer.dart';
import '../../models/bearer_credential.dart';
import '../../models/control_api.dart';

abstract interface class ControlClientService {
  Future<DeviceCredential> pair(PairingOffer offer, String deviceName);

  Future<WebSocket> connect(PairedHost host);
}

/// Talks to a host whose certificate must match the fingerprint learned while
/// pairing; certificate authorities play no part.
class PinnedControlClientService implements ControlClientService {
  const PinnedControlClientService();

  static const String _pairingScheme = 'https';
  static const String _controlScheme = 'wss';
  static const Duration _connectTimeout = Duration(seconds: 4);
  static const Duration _responseTimeout = Duration(seconds: 10);

  @override
  Future<DeviceCredential> pair(PairingOffer offer, String deviceName) =>
      _withClient(offer.endpoint, (client, address) async {
        final request = await client.postUrl(
          Uri(
            scheme: _pairingScheme,
            host: address,
            port: offer.endpoint.port,
            path: ControlApi.pairingPath,
          ),
        );
        request.headers.contentType = ContentType.json;
        request.write(
          jsonEncode({
            ControlApi.codeKey: offer.code,
            ControlApi.deviceNameKey: deviceName,
          }),
        );
        final response = await request.close();
        final body = await utf8.decodeStream(response);
        if (response.statusCode != HttpStatus.created) {
          throw const ControlException(
            ControlErrorCode.pairingRejected,
            'The computer rejected the pairing code',
          );
        }
        return _parseCredential(body);
      });

  @override
  Future<WebSocket> connect(PairedHost host) =>
      _withClient(host.endpoint, (client, address) async {
        final socket = await WebSocket.connect(
          Uri(
            scheme: _controlScheme,
            host: address,
            port: host.endpoint.port,
            path: ControlApi.controlPath,
          ).toString(),
          headers: {
            HttpHeaders.authorizationHeader: BearerCredential.encode(
              host.credential,
            ),
          },
          customClient: client,
        );
        socket.pingInterval = ControlApi.keepAliveInterval;
        return socket;
      });

  Future<T> _withClient<T>(
    HostEndpoint endpoint,
    Future<T> Function(HttpClient client, String address) action,
  ) async {
    final address = await _findReachableAddress(endpoint);
    final client = HttpClient(context: SecurityContext())
      ..connectionTimeout = _connectTimeout
      ..badCertificateCallback = (certificate, _, _) =>
          _matches(certificate, endpoint.fingerprint);
    try {
      return await action(client, address).timeout(_responseTimeout);
    } on WebSocketException catch (exception) {
      if (exception.httpStatusCode == HttpStatus.unauthorized) {
        throw const ControlException(
          ControlErrorCode.unauthorized,
          'The computer no longer accepts this device',
        );
      }
      throw _unreachable;
    } on IOException {
      throw _unreachable;
    } on TimeoutException {
      throw _unreachable;
    } finally {
      client.close();
    }
  }

  /// Races a TLS handshake against every known address, since a computer often
  /// has interfaces the phone cannot reach, and keeps the first one that proves
  /// the expected identity.
  Future<String> _findReachableAddress(HostEndpoint endpoint) async {
    final winner = Completer<String>();
    var hasIdentityMismatch = false;
    final attempts = endpoint.addresses.map((address) async {
      try {
        final socket = await SecureSocket.connect(
          address,
          endpoint.port,
          context: SecurityContext(),
          timeout: _connectTimeout,
          onBadCertificate: (certificate) {
            final isExpected = _matches(certificate, endpoint.fingerprint);
            if (!isExpected) hasIdentityMismatch = true;
            return isExpected;
          },
        );
        socket.destroy();
        if (!winner.isCompleted) winner.complete(address);
      } on IOException {
        return;
      }
    });
    unawaited(
      Future.wait(attempts).then((_) {
        if (winner.isCompleted) return;
        winner.completeError(
          hasIdentityMismatch ? _identityMismatch : _unreachable,
        );
      }),
    );
    return winner.future.timeout(
      _responseTimeout,
      onTimeout: () => throw _unreachable,
    );
  }

  bool _matches(X509Certificate certificate, String fingerprint) =>
      sha256.convert(certificate.der).toString() == fingerprint;

  DeviceCredential _parseCredential(String body) {
    try {
      if (jsonDecode(body) case {
        ControlApi.deviceIdKey: final String deviceId,
        ControlApi.tokenKey: final String token,
      }) {
        return DeviceCredential(deviceId: deviceId, token: token);
      }
    } on FormatException {
      throw _unexpectedAnswer;
    }
    throw _unexpectedAnswer;
  }

  static const ControlException _unreachable = ControlException(
    ControlErrorCode.hostUnreachable,
    'The computer did not answer on any known address',
  );
  static const ControlException _identityMismatch = ControlException(
    ControlErrorCode.hostIdentityMismatch,
    'The certificate does not match the paired computer',
  );
  static const ControlException _unexpectedAnswer = ControlException(
    ControlErrorCode.unexpected,
    'The computer sent an unexpected answer',
  );
}
