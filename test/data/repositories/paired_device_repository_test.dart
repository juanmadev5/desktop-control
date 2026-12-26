import 'package:desktop_control/data/repositories/paired_device_repository.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/in_memory_secure_storage.dart';

void main() {
  late InMemorySecureStorage storage;
  late SecurePairedDeviceRepository sut;

  setUp(() {
    storage = InMemorySecureStorage();
    sut = SecurePairedDeviceRepository(storage);
  });

  group('given a registered device', () {
    late DeviceCredential credential;

    setUp(() async => credential = await sut.register('Phone'));

    test('when it authenticates then it is recognized', () {
      // When
      final device = sut.authenticate(credential);

      // Then
      expect(device?.name, 'Phone');
    });

    test('when the token is wrong then it is rejected', () {
      // When
      final device = sut.authenticate(
        DeviceCredential(deviceId: credential.deviceId, token: 'wrong'),
      );

      // Then
      expect(device, isNull);
    });

    test('when its token is used with another id then it is rejected', () {
      // When
      final device = sut.authenticate(
        DeviceCredential(deviceId: 'other', token: credential.token),
      );

      // Then
      expect(device, isNull);
    });

    test('when it is stored then the token itself is not saved', () {
      // Then
      expect(
        storage.contentByKey.values.join(),
        isNot(contains(credential.token)),
      );
    });

    test('when the app restarts then it is still recognized', () async {
      // Given
      final restarted = SecurePairedDeviceRepository(storage);

      // When
      await restarted.load();

      // Then
      expect(restarted.authenticate(credential)?.id, credential.deviceId);
    });

    test(
      'when it is revoked then it is rejected even after a restart',
      () async {
        // Given
        final restarted = SecurePairedDeviceRepository(storage);

        // When
        await sut.revoke(credential.deviceId);
        await restarted.load();

        // Then
        expect(sut.authenticate(credential), isNull);
        expect(restarted.authenticate(credential), isNull);
      },
    );
  });

  group('given several devices registering at once', () {
    test('when all finish then none is lost', () async {
      // When
      final credentials = await Future.wait([
        for (var i = 0; i < 5; i++) sut.register('Phone $i'),
      ]);
      final restarted = SecurePairedDeviceRepository(storage);
      await restarted.load();

      // Then
      expect(credentials.map(restarted.authenticate), everyElement(isNotNull));
    });
  });
}
