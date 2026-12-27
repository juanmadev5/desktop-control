import 'package:desktop_control/data/models/pairing_link_codec.dart';
import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/data/services/network/control_client_service.dart';
import 'package:desktop_control/data/services/network/device_name_service.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/pairing_offer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/in_memory_secure_storage.dart';

class _MockClient extends Mock implements ControlClientService {}

class _MockDeviceName extends Mock implements DeviceNameService {}

void main() {
  final offer = PairingOffer(
    endpoint: HostEndpoint(
      name: 'PC',
      addresses: const ['10.0.0.2', '10.0.0.3'],
      port: 47800,
      fingerprint: 'ab' * 32,
    ),
    code: 'code',
  );

  setUpAll(() => registerFallbackValue(offer));

  test('given a paired computer when restarting then it is kept', () async {
    // Given
    final storage = InMemorySecureStorage();
    final client = _MockClient();
    final deviceName = _MockDeviceName();
    when(deviceName.readName).thenAnswer((_) async => 'Phone');
    when(() => client.pair(any(), 'Phone')).thenAnswer(
      (_) async => const DeviceCredential(deviceId: 'id', token: 'token'),
    );
    await SecurePairedHostRepository(
      storage,
      client,
      deviceName,
    ).pair(PairingLinkCodec.encode(offer));
    final sut = SecurePairedHostRepository(storage, client, deviceName);

    // When
    await sut.load();

    // Then
    final host = sut.pairedHost;
    expect(host?.endpoint.name, 'PC');
    expect(host?.endpoint.addresses, ['10.0.0.2', '10.0.0.3']);
    expect(host?.endpoint.port, 47800);
    expect(host?.endpoint.fingerprint, 'ab' * 32);
    expect(host?.credential.deviceId, 'id');
    expect(host?.credential.token, 'token');
  });
}
