import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:desktop_control/data/repositories/host_identity_repository.dart';
import 'package:desktop_control/data/repositories/paired_device_repository.dart';
import 'package:desktop_control/data/repositories/pairing_code_repository.dart';
import 'package:desktop_control/data/repositories/remote_access_repository.dart';
import 'package:desktop_control/data/repositories/system_tray_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/host_identity.dart';
import 'package:desktop_control/domain/models/paired_device.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/pairing_offer.dart';
import 'package:desktop_control/domain/models/remote_request_handler.dart';
import 'package:desktop_control/ui/host/view_models/host_cubit.dart';
import 'package:desktop_control/ui/host/view_models/host_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockIdentities extends Mock implements HostIdentityRepository {}

class _MockPairedDevices extends Mock implements PairedDeviceRepository {}

class _MockPairingCodes extends Mock implements PairingCodeRepository {}

class _MockRemoteAccess extends Mock implements RemoteAccessRepository {}

class _MockSystemTray extends Mock implements SystemTrayRepository {}

class _MockRequestHandler extends Mock implements RemoteRequestHandler {}

void main() {
  const identity = HostIdentity(
    certificatePem: 'certificate',
    privateKeyPem: 'key',
    fingerprint: 'f',
  );
  const endpoint = HostEndpoint(
    name: 'PC',
    addresses: ['10.0.0.2'],
    port: 1,
    fingerprint: 'f',
  );
  final device = PairedDevice(
    id: 'id',
    name: 'Phone',
    pairedAt: DateTime(2026),
  );
  final code = PairingCode(value: 'code', expiresAt: DateTime(2026));
  late _MockIdentities identities;
  late _MockPairedDevices pairedDevices;
  late _MockPairingCodes pairingCodes;
  late _MockRemoteAccess remoteAccess;
  late _MockSystemTray systemTray;
  late StreamController<void> serverToggles;
  late StreamController<List<PairedDevice>> deviceChanges;

  setUpAll(() {
    registerFallbackValue(identity);
    registerFallbackValue(_MockRequestHandler());
    registerFallbackValue(code);
  });

  setUp(() {
    identities = _MockIdentities();
    pairedDevices = _MockPairedDevices();
    pairingCodes = _MockPairingCodes();
    remoteAccess = _MockRemoteAccess();
    systemTray = _MockSystemTray();
    serverToggles = StreamController.broadcast();
    when(() => systemTray.serverToggles)
        .thenAnswer((_) => serverToggles.stream);
    deviceChanges = StreamController.broadcast();
    when(identities.load).thenAnswer((_) async => identity);
    when(pairedDevices.load).thenAnswer((_) async {});
    when(() => pairedDevices.devices).thenReturn(const []);
    when(() => pairedDevices.devicesChanges)
        .thenAnswer((_) => deviceChanges.stream);
    when(pairingCodes.issue).thenReturn(code);
    when(() => remoteAccess.start(any(), any())).thenAnswer((_) async {});
    when(remoteAccess.stop).thenAnswer((_) async {});
    when(remoteAccess.readEndpoint).thenAnswer((_) async => endpoint);
    when(() => remoteAccess.createPairingLink(any()))
        .thenAnswer((_) async => 'link');
    when(() => remoteAccess.disconnect(any())).thenAnswer((_) async {});
    when(() => remoteAccess.connectedDeviceIds).thenReturn(const {});
    when(() => remoteAccess.connectedDeviceIdsChanges)
        .thenAnswer((_) => const Stream.empty());
  });

  HostCubit build() => HostCubit(
    identities: identities,
    pairedDevices: pairedDevices,
    pairingCodes: pairingCodes,
    remoteAccess: remoteAccess,
    requestHandler: _MockRequestHandler(),
    systemTray: systemTray,
  );

  Matcher runningWithLink(String? link) =>
      isA<HostRunning>().having((state) => state.pairingLink, 'link', link);

  blocTest<HostCubit, HostState>(
    'given a busy port when starting then it reports the failure',
    setUp: () => when(() => remoteAccess.start(any(), any())).thenThrow(
      const ControlException(ControlErrorCode.serverStartFailed, 'busy'),
    ),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => [
      isA<HostStarting>(),
      isA<HostUnavailable>().having(
        (state) => state.code,
        'code',
        ControlErrorCode.serverStartFailed,
      ),
    ],
  );

  blocTest<HostCubit, HostState>(
    'given damaged data when starting then it reports the failure',
    setUp: () => when(identities.load).thenThrow(
      const ControlException(ControlErrorCode.storedDataDamaged, 'damaged'),
    ),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => [
      isA<HostStarting>(),
      isA<HostUnavailable>().having(
        (state) => state.code,
        'code',
        ControlErrorCode.storedDataDamaged,
      ),
    ],
  );

  blocTest<HostCubit, HostState>(
    'given an unreadable network when starting then the port is released',
    setUp: () => when(remoteAccess.readEndpoint).thenThrow(
      const ControlException(ControlErrorCode.networkUnavailable, 'none'),
    ),
    build: build,
    act: (cubit) => cubit.start(),
    expect: () => [isA<HostStarting>(), isA<HostUnavailable>()],
    verify: (_) => verifyInOrder([
      () => remoteAccess.start(any(), any()),
      remoteAccess.stop,
    ]),
  );

  blocTest<HostCubit, HostState>(
    'given an open pairing when the server stops then the code is discarded',
    build: build,
    act: (cubit) async {
      await cubit.start();
      await cubit.openPairing();
      await cubit.stop();
    },
    expect: () => [
      isA<HostStarting>(),
      runningWithLink(null),
      runningWithLink('link'),
      runningWithLink(null),
      isA<HostStopped>(),
    ],
    verify: (_) {
      verify(pairingCodes.discard).called(1);
      verify(remoteAccess.stop).called(greaterThanOrEqualTo(1));
    },
  );

  blocTest<HostCubit, HostState>(
    'given an open pairing when a phone pairs then the code is hidden',
    build: build,
    act: (cubit) async {
      await cubit.start();
      await cubit.openPairing();
      when(() => pairedDevices.devices).thenReturn([device]);
      deviceChanges.add([device]);
    },
    skip: 3,
    expect: () => [runningWithLink(null)],
  );

  blocTest<HostCubit, HostState>(
    'given a storage failure when revoking then the phone is disconnected',
    setUp: () => when(() => pairedDevices.revoke('id')).thenThrow(
      const ControlException(ControlErrorCode.secureStorageUnavailable, 'x'),
    ),
    build: build,
    act: (cubit) async {
      await cubit.start();
      await cubit.revoke('id');
    },
    skip: 2,
    expect: () => [
      isA<HostRunning>().having(
        (state) => state.failure,
        'failure',
        ControlErrorCode.secureStorageUnavailable,
      ),
    ],
    verify: (_) => verify(() => remoteAccess.disconnect('id')).called(1),
  );

  blocTest<HostCubit, HostState>(
    'given the tray when its server option is chosen twice then the server '
    'stops and starts',
    build: build,
    act: (cubit) async {
      await cubit.start();
      serverToggles.add(null);
      await pumpEventQueue();
      serverToggles.add(null);
      await pumpEventQueue();
    },
    verify: (cubit) {
      expect(cubit.state, isA<HostRunning>());
      verifyInOrder([
        () => remoteAccess.start(any(), any()),
        remoteAccess.stop,
        () => remoteAccess.start(any(), any()),
      ]);
    },
  );
}
