import 'dart:async';

import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/ui/remote_settings/view_models/remote_settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPairedHosts extends Mock implements PairedHostRepository {}

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

void main() {
  test(
    'given a closed screen when unpairing ends then nothing fails',
    () async {
      // Given
      final pairedHosts = _MockPairedHosts();
      final remoteDesktop = _MockRemoteDesktop();
      final removal = Completer<void>();
      when(() => pairedHosts.pairedHost).thenReturn(
        const PairedHost(
          endpoint: HostEndpoint(
            name: 'PC',
            addresses: ['10.0.0.2'],
            port: 1,
            fingerprint: 'f',
          ),
          credential: DeviceCredential(deviceId: 'id', token: 'token'),
        ),
      );
      when(pairedHosts.forget).thenAnswer((_) => removal.future);
      when(remoteDesktop.disconnect).thenAnswer((_) async {});
      final sut = RemoteSettingsCubit(pairedHosts, remoteDesktop);
      final unpairing = sut.forgetHost();
      await sut.close();

      // When
      removal.complete();

      // Then
      await expectLater(unpairing, completes);
      verify(remoteDesktop.disconnect).called(1);
    },
  );
}
