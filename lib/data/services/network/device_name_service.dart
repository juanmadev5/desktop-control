import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/paired_device.dart';

abstract interface class DeviceNameService {
  Future<String> readName();
}

class AndroidDeviceNameService implements DeviceNameService {
  const AndroidDeviceNameService(this._deviceInfo);

  final DeviceInfoPlugin _deviceInfo;

  @override
  Future<String> readName() async {
    final androidInfo = await _readAndroidInfo();
    final fullName = '${androidInfo.manufacturer} ${androidInfo.model}'.trim();
    if (fullName.length <= PairedDevice.maxNameLength) return fullName;
    return fullName.substring(0, PairedDevice.maxNameLength);
  }

  Future<AndroidDeviceInfo> _readAndroidInfo() async {
    try {
      return await _deviceInfo.androidInfo;
    } on PlatformException catch (exception) {
      throw ControlException(
        ControlErrorCode.unexpected,
        'The name of the phone could not be read: ${exception.code}',
      );
    }
  }
}
