import 'package:desktop_control/data/repositories/host_identity_repository.dart';
import 'package:desktop_control/data/services/certificate/certificate_service.dart';
import 'package:desktop_control/domain/models/host_identity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/in_memory_secure_storage.dart';

class _MockCertificates extends Mock implements CertificateService {}

void main() {
  test('given a stored identity when restarting then it is the same', () async {
    // Given
    final storage = InMemorySecureStorage();
    final certificates = _MockCertificates();
    when(certificates.generateIdentity).thenAnswer(
      (_) async => const HostIdentity(
        certificatePem: 'certificate',
        privateKeyPem: 'key',
        fingerprint: 'fingerprint',
      ),
    );
    await SecureHostIdentityRepository(storage, certificates).load();

    // When
    final identity = await SecureHostIdentityRepository(
      storage,
      certificates,
    ).load();

    // Then
    expect(identity.certificatePem, 'certificate');
    expect(identity.privateKeyPem, 'key');
    expect(identity.fingerprint, 'fingerprint');
    verify(certificates.generateIdentity).called(1);
  });
}
