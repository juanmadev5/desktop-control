import 'package:device_info_plus/device_info_plus.dart';

import '../../../domain/models/paired_device.dart';

abstract interface class DeviceNameService {
  Future<String> readName();
}

class AndroidDeviceNameService implements DeviceNameService {
  const AndroidDeviceNameService(this._deviceInfo);

  final DeviceInfoPlugin _deviceInfo;

  @override
  Future<String> readName() async {
    final androidInfo = await _deviceInfo.androidInfo;
    final fullName = '${androidInfo.manufacturer} ${androidInfo.model}'.trim();
    if (fullName.length <= PairedDevice.maxNameLength) return fullName;
    return fullName.substring(0, PairedDevice.maxNameLength);
  }
}
