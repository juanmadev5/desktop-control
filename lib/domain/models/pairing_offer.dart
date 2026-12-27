import 'paired_host.dart';

class PairingCode {
  const PairingCode({required this.value, required this.expiresAt});

  static const Duration validity = Duration(minutes: 2);

  final String value;
  final DateTime expiresAt;
}

class PairingOffer {
  const PairingOffer({required this.endpoint, required this.code});

  final HostEndpoint endpoint;
  final String code;
}
