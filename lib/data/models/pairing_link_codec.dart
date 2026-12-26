import 'dart:io';

import '../../domain/models/control_exception.dart';
import '../../domain/models/paired_host.dart';
import '../../domain/models/pairing_offer.dart';

/// Converts a pairing offer to and from the link shown as a QR code.
abstract final class PairingLinkCodec {
  static const String _scheme = 'desktopcontrol';
  static const String _action = 'pair';
  static const String _nameKey = 'name';
  static const String _addressKey = 'address';
  static const String _portKey = 'port';
  static const String _fingerprintKey = 'fingerprint';
  static const String _codeKey = 'code';
  static const int _maxPort = 65535;
  static const int maxAddresses = 16;
  static final RegExp _fingerprintPattern = RegExp(r'^[0-9a-f]{64}$');

  static String encode(PairingOffer offer) => Uri(
    scheme: _scheme,
    host: _action,
    queryParameters: {
      _nameKey: offer.endpoint.name,
      _addressKey: offer.endpoint.addresses,
      _portKey: '${offer.endpoint.port}',
      _fingerprintKey: offer.endpoint.fingerprint,
      _codeKey: offer.code,
    },
  ).toString();

  static PairingOffer decode(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != _scheme || uri.host != _action) {
      throw _invalid;
    }
    final Map<String, List<String>> parameters;
    try {
      parameters = uri.queryParametersAll;
    } on FormatException {
      throw _invalid;
    }
    final addresses = parameters[_addressKey] ?? const <String>[];
    final port = int.tryParse(parameters[_portKey]?.first ?? '');
    final fingerprint = parameters[_fingerprintKey]?.first ?? '';
    final code = parameters[_codeKey]?.first ?? '';
    final hasValidAddresses =
        addresses.isNotEmpty &&
        addresses.length <= maxAddresses &&
        addresses.every((address) => InternetAddress.tryParse(address) != null);
    if (!hasValidAddresses || code.isEmpty) throw _invalid;
    if (port == null || port < 1 || port > _maxPort) throw _invalid;
    if (!_fingerprintPattern.hasMatch(fingerprint)) throw _invalid;
    return PairingOffer(
      endpoint: HostEndpoint(
        name: parameters[_nameKey]?.first ?? addresses.first,
        addresses: addresses,
        port: port,
        fingerprint: fingerprint,
      ),
      code: code,
    );
  }

  static const ControlException _invalid = ControlException(
    ControlErrorCode.invalidPairingLink,
    'The pairing link is malformed',
  );
}
