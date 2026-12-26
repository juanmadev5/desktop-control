import 'device_credential.dart';

class HostEndpoint {
  const HostEndpoint({
    required this.name,
    required this.addresses,
    required this.port,
    required this.fingerprint,
  });

  final String name;
  final List<String> addresses;
  final int port;
  final String fingerprint;
}

class PairedHost {
  const PairedHost({required this.endpoint, required this.credential});

  final HostEndpoint endpoint;
  final DeviceCredential credential;
}
