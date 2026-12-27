import 'package:desktop_control/data/repositories/host_identity_repository.dart';
import 'package:desktop_control/data/repositories/paired_device_repository.dart';
import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/data/repositories/pointer_preferences_repository.dart';
import 'package:desktop_control/data/services/certificate/certificate_service.dart';
import 'package:desktop_control/data/services/network/control_client_service.dart';
import 'package:desktop_control/data/services/network/device_name_service.dart';
import 'package:desktop_control/data/services/secure_storage/secure_storage_service.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/matchers.dart';

class _MockStorage extends Mock implements SecureStorageService {}

class _MockCertificates extends Mock implements CertificateService {}

class _MockClient extends Mock implements ControlClientService {}

class _MockDeviceName extends Mock implements DeviceNameService {}

void main() {
  late _MockStorage storage;

  setUp(() => storage = _MockStorage());

  final loadByName = <String, Future<void> Function()>{
    'the identity': () =>
        SecureHostIdentityRepository(storage, _MockCertificates()).load(),
    'the paired phones': () => SecurePairedDeviceRepository(storage).load(),
    'the paired computer': () => SecurePairedHostRepository(
      storage,
      _MockClient(),
      _MockDeviceName(),
    ).load(),
    'the preferences': () => StoredPointerPreferencesRepository(storage).load(),
  };
  const damagedContents = ['{cut', '{}', '[{}]', 'null', '"text"'];

  loadByName.forEach((name, load) {
    for (final content in damagedContents) {
      test('given $content when loading $name then it is reported and '
          'kept', () async {
        // Given
        when(() => storage.read(any())).thenAnswer((_) async => content);

        // When
        final loading = load();

        // Then
        await expectLater(
          loading,
          throwsControlException(ControlErrorCode.storedDataDamaged),
        );
        verifyNever(() => storage.write(any(), any()));
        verifyNever(() => storage.delete(any()));
      });
    }
  });

  test('given a phone with an impossible date when loading then it is '
      'reported', () async {
    // Given
    when(() => storage.read(any())).thenAnswer(
      (_) async =>
          '[{"id":"id","name":"Phone","pairedAt":"never","tokenHash":"hash"}]',
    );

    // When
    final loading = SecurePairedDeviceRepository(storage).load();

    // Then
    await expectLater(
      loading,
      throwsControlException(ControlErrorCode.storedDataDamaged),
    );
  });

  test('given preferences out of range when loading then it is '
      'reported', () async {
    // Given
    when(() => storage.read(any()))
        .thenAnswer((_) async => '{"sensitivity":9999,"acceleration":0}');

    // When
    final loading = StoredPointerPreferencesRepository(storage).load();

    // Then
    await expectLater(
      loading,
      throwsControlException(ControlErrorCode.storedDataDamaged),
    );
  });
}
