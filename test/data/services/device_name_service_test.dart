import 'package:desktop_control/data/services/network/device_name_service.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/matchers.dart';

class _MockDeviceInfo extends Mock implements DeviceInfoPlugin {}

void main() {
  test('given a platform failure when reading the name then it is '
      'reported', () async {
    // Given
    final deviceInfo = _MockDeviceInfo();
    when(() => deviceInfo.androidInfo)
        .thenAnswer((_) async => throw PlatformException(code: 'failed'));

    // When
    final reading = AndroidDeviceNameService(deviceInfo).readName();

    // Then
    await expectLater(
      reading,
      throwsControlException(ControlErrorCode.unexpected),
    );
  });
}
