import 'dart:io';

import '../../../domain/models/control_exception.dart';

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
    final interfaces = await _listInterfaces();
    return [
      for (final interface in interfaces)
        for (final address in interface.addresses) address.address,
    ];
  }

  Future<List<NetworkInterface>> _listInterfaces() async {
    try {
      return await NetworkInterface.list(type: InternetAddressType.IPv4);
    } on IOException {
      throw const ControlException(
        ControlErrorCode.networkUnavailable,
        'The network interfaces could not be listed',
      );
    }
  }
}
