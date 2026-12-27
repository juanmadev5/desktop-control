import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/ui/remote_pairing/view_models/remote_pairing_cubit.dart';
import 'package:desktop_control/ui/remote_pairing/view_models/remote_pairing_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPairedHosts extends Mock implements PairedHostRepository {}

void main() {
  late _MockPairedHosts pairedHosts;

  setUp(() => pairedHosts = _MockPairedHosts());

  blocTest<RemotePairingCubit, RemotePairingState>(
    'given a valid link when it is scanned repeatedly then it pairs once',
    setUp: () => when(() => pairedHosts.pair('link')).thenAnswer((_) async {}),
    build: () => RemotePairingCubit(pairedHosts),
    act: (cubit) => Future.wait([cubit.pair('link'), cubit.pair('link')]),
    expect: () => [
      isA<RemotePairingInProgress>(),
      isA<RemotePairingCompleted>(),
    ],
    verify: (_) => verify(() => pairedHosts.pair('link')).called(1),
  );

  blocTest<RemotePairingCubit, RemotePairingState>(
    'given a rejected code when pairing then it can be tried again',
    setUp: () => when(() => pairedHosts.pair('link')).thenThrow(
      const ControlException(ControlErrorCode.pairingRejected, 'expired'),
    ),
    build: () => RemotePairingCubit(pairedHosts),
    act: (cubit) async {
      await cubit.pair('link');
      cubit.restart();
    },
    expect: () => [
      isA<RemotePairingInProgress>(),
      isA<RemotePairingFailed>().having(
        (state) => state.code,
        'code',
        ControlErrorCode.pairingRejected,
      ),
      isA<RemotePairingIdle>(),
    ],
  );

  test('given a closed screen when pairing ends then nothing fails', () async {
    // Given
    final answer = Completer<void>();
    when(() => pairedHosts.pair('link')).thenAnswer((_) => answer.future);
    final sut = RemotePairingCubit(pairedHosts);
    final pairing = sut.pair('link');
    await sut.close();

    // When
    answer.complete();

    // Then
    await expectLater(pairing, completes);
  });
}
