import 'dart:async';

import 'package:desktop_control/data/repositories/pointer_preferences_repository.dart';
import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/pointer_button.dart';
import 'package:desktop_control/domain/models/pointer_preferences.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/ui/remote_pointer/view_models/remote_pointer_cubit.dart';
import 'package:desktop_control/ui/remote_pointer/view_models/remote_pointer_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPointerPreferences extends Mock
    implements PointerPreferencesRepository {}

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

void main() {
  const slow = Duration(seconds: 10);
  late _MockRemoteDesktop remoteDesktop;
  late List<String> sent;
  late RemotePointerCubit sut;
  late _MockPointerPreferences pointerPreferences;

  setUpAll(() => registerFallbackValue(const ReadVolumeCommand()));

  setUp(() {
    remoteDesktop = _MockRemoteDesktop();
    sent = [];
    pointerPreferences = _MockPointerPreferences();
    when(() => pointerPreferences.preferences).thenReturn(PointerPreferences());
    sut = RemotePointerCubit(remoteDesktop, pointerPreferences);
  });

  tearDown(() => sut.close());

  String describe(RemoteCommand command) => switch (command) {
    MovePointerCommand(:final deltaX, :final deltaY) => 'move $deltaX,$deltaY',
    ClickPointerCommand(:final button) => 'click ${button.name}',
    ScrollPointerCommand(:final notches) => 'scroll $notches',
    _ => 'other',
  };

  void replyWith(Future<void> Function() reply) =>
      when(() => remoteDesktop.send(any())).thenAnswer((invocation) async {
        sent.add(
          describe(invocation.positionalArguments.single as RemoteCommand),
        );
        await reply();
        return null;
      });

  test('given a slow network when moving and clicking then movements merge '
      'without passing the click', () async {
    // Given
    final firstReply = Completer<void>();
    replyWith(() => firstReply.future);

    // When
    sut
      ..move(const Offset(1, 0), slow)
      ..move(const Offset(10, 0), slow)
      ..move(const Offset(10, 5), slow)
      ..click(PointerButton.right)
      ..move(const Offset(3, 0), slow);
    firstReply.complete();
    await pumpEventQueue();

    // Then
    expect(sent, ['move 1,0', 'move 20,5', 'click right', 'move 3,0']);
  });

  test(
    'given movements below a pixel when they add up then none is lost',
    () async {
      // Given
      replyWith(() async {});

      // When
      for (var i = 0; i < 8; i++) {
        sut.move(const Offset(0.25, -0.25), slow);
        await pumpEventQueue();
      }

      // Then
      expect(sent, ['move 1,-1', 'move 1,-1']);
    },
  );

  test(
    'given the same distance when moving faster then it goes further',
    () async {
      // Given
      replyWith(() async {});

      // When
      sut.move(const Offset(20, 0), slow);
      await pumpEventQueue();
      sut.move(const Offset(20, 0), const Duration(milliseconds: 10));
      await pumpEventQueue();

      // Then
      expect(sent, ['move 20,0', 'move 80,0']);
    },
  );

  test(
    'given an unsupported computer when moving a lot then it fails once',
    () async {
      // Given
      replyWith(
        () async => throw const ControlException(
          ControlErrorCode.pointerUnavailable,
          'wayland',
        ),
      );
      final states = <RemotePointerState>[];
      final subscription = sut.stream.listen(states.add);

      // When
      for (var i = 0; i < 3; i++) {
        sut.move(const Offset(5, 0), slow);
        await pumpEventQueue();
      }

      // Then
      expect(states, [isA<RemotePointerFailed>()]);
      await subscription.cancel();
    },
  );

  final expectedByPreferences = {
    PointerPreferences(sensitivity: 50): 'move 40,0',
    PointerPreferences(sensitivity: 200): 'move 160,0',
    PointerPreferences(acceleration: 0): 'move 20,0',
    PointerPreferences(acceleration: 200): 'move 140,0',
  };
  expectedByPreferences.forEach((preferences, expected) {
    test('given sensitivity ${preferences.sensitivity} and acceleration '
        '${preferences.acceleration} when moving fast then it is '
        '"$expected"', () async {
      // Given
      replyWith(() async {});
      when(() => pointerPreferences.preferences).thenReturn(preferences);

      // When
      sut.move(const Offset(20, 0), const Duration(milliseconds: 10));
      await pumpEventQueue();

      // Then
      expect(sent, [expected]);
    });
  });

  test(
    'given a slow network when scrolling then waiting notches merge',
    () async {
      // Given
      final firstReply = Completer<void>();
      replyWith(() => firstReply.future);

      // When
      sut
        ..scroll(1)
        ..scroll(1)
        ..scroll(2)
        ..move(const Offset(5, 0), slow)
        ..scroll(-1);
      firstReply.complete();
      await pumpEventQueue();

      // Then
      expect(sent, ['scroll 1', 'scroll 3', 'move 5,0', 'scroll -1']);
    },
  );
}
