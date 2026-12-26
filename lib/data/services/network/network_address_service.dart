import 'dart:io';

abstract interface class NetworkAddressService {
  String get hostName;

  Future<List<String>> localAddresses();
}

class SystemNetworkAddressService implements NetworkAddressService {
  const SystemNetworkAddressService();

  @override
  String get hostName => Platform.localHostname;

  @override
  Future<List<String>> localAddresses() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    );
    return [
      for (final interface in interfaces)
        for (final address in interface.addresses) address.address,
    ];
  }
}
