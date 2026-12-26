import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/domain/models/volume_state.dart';
import 'package:desktop_control/ui/remote_control/view_models/remote_control_cubit.dart';
import 'package:desktop_control/ui/remote_control/view_models/remote_control_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPairedHosts extends Mock implements PairedHostRepository {}

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

const _host = PairedHost(
  endpoint: HostEndpoint(
    name: 'PC',
    addresses: ['10.0.0.2'],
    port: 1,
    fingerprint: 'f',
  ),
  credential: DeviceCredential(deviceId: 'id', token: 'token'),
);

void main() {
  late _MockPairedHosts pairedHosts;
  late _MockRemoteDesktop remoteDesktop;
  late StreamController<void> losses;

  setUpAll(() {
    registerFallbackValue(_host);
    registerFallbackValue(const ReadVolumeCommand());
  });

  setUp(() {
    pairedHosts = _MockPairedHosts();
    remoteDesktop = _MockRemoteDesktop();
    losses = StreamController.broadcast();
    when(() => pairedHosts.pairedHost).thenReturn(_host);
    when(() => remoteDesktop.connectionLosses).thenAnswer((_) => losses.stream);
    when(() => remoteDesktop.connect(any())).thenAnswer((_) async {});
    when(remoteDesktop.disconnect).thenAnswer((_) async {});
  });

  RemoteControlCubit build() => RemoteControlCubit(pairedHosts, remoteDesktop);

  RemoteControlConnected connectedAt(int level) => RemoteControlConnected(
    hostName: 'PC',
    volume: VolumeState(level: level, isMuted: false),
  );

  blocTest<RemoteControlCubit, RemoteControlState>(
    'given a computer without audio when connecting then text still works',
    setUp: () => when(() => remoteDesktop.send(any())).thenThrow(
      const ControlException(ControlErrorCode.volumeUnavailable, 'no sink'),
    ),
    build: build,
    act: (cubit) => cubit.connect(),
    expect: () => [
      isA<RemoteControlConnecting>(),
      isA<RemoteControlConnected>().having(
        (state) => state.volume,
        'volume',
        isNull,
      ),
    ],
  );

  blocTest<RemoteControlCubit, RemoteControlState>(
    'given a revoked phone when connecting then it reports the lost access',
    setUp: () => when(() => remoteDesktop.connect(any())).thenThrow(
      const ControlException(ControlErrorCode.unauthorized, 'revoked'),
    ),
    build: build,
    act: (cubit) => cubit.connect(),
    expect: () => [
      isA<RemoteControlConnecting>(),
      isA<RemoteControlDisconnected>().having(
        (state) => state.code,
        'code',
        ControlErrorCode.unauthorized,
      ),
    ],
  );

  blocTest<RemoteControlCubit, RemoteControlState>(
    'given a connection when it is lost then it reports the disconnection',
    build: build,
    seed: () => connectedAt(10),
    act: (_) => losses.add(null),
    expect: () => [isA<RemoteControlDisconnected>()],
  );

  test(
    'given a level in flight when more arrive then only the last is sent',
    () async {
      // Given
      final sentLevels = <int>[];
      final firstReply = Completer<void>();
      when(() => remoteDesktop.send(any())).thenAnswer((invocation) async {
        final command = invocation.positionalArguments.single;
        if (command is! SetVolumeCommand) {
          return VolumeState(level: 10, isMuted: false);
        }
        sentLevels.add(command.level);
        if (sentLevels.length == 1) await firstReply.future;
        return VolumeState(level: command.level, isMuted: false);
      });
      final sut = build();
      await sut.connect();

      // When
      final dragging = sut.setLevel(20);
      await sut.setLevel(30);
      await sut.setLevel(40);
      firstReply.complete();
      await dragging;

      // Then
      expect(sentLevels, [20, 40]);
      expect((sut.state as RemoteControlConnected).volume?.level, 40);
      await sut.close();
    },
  );

  test('given quick steps when the computer had another level then the last '
      'answer corrects it', () async {
    // Given
    final replies = <Completer<VolumeState>>[];
    when(() => remoteDesktop.send(any())).thenAnswer((invocation) async {
      if (invocation.positionalArguments.single is! ChangeVolumeCommand) {
        return VolumeState(level: 10, isMuted: false);
      }
      replies.add(Completer());
      return replies.last.future;
    });
    final sut = build();
    await sut.connect();
    int? shownLevel() => (sut.state as RemoteControlConnected).volume?.level;

    // When
    final steps = [sut.stepLevel(2), sut.stepLevel(2)];
    final expectedLevel = shownLevel();
    replies.first.complete(VolumeState(level: 62, isMuted: false));
    await pumpEventQueue();
    final levelAfterFirstReply = shownLevel();
    replies.last.complete(VolumeState(level: 64, isMuted: false));
    await Future.wait(steps);

    // Then
    expect(expectedLevel, 14);
    expect(levelAfterFirstReply, 14);
    expect(shownLevel(), 64);
    await sut.close();
  });

  test('given a rejected text when sending then it reports failure', () async {
    // Given
    when(() => remoteDesktop.send(any()))
        .thenAnswer((_) async => VolumeState(level: 10, isMuted: false));
    final sut = build();
    await sut.connect();
    when(() => remoteDesktop.send(any())).thenThrow(
      const ControlException(ControlErrorCode.textInputUnavailable, 'wayland'),
    );

    // When
    final wasTyped = await sut.sendText('hello');

    // Then
    final state = sut.state as RemoteControlConnected;
    expect(wasTyped, isFalse);
    expect(state.isSendingText, isFalse);
    expect(state.failure, ControlErrorCode.textInputUnavailable);
    await sut.close();
  });
}
