import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/ui/remote_keyboard/view_models/remote_keyboard_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

void main() {
  late _MockRemoteDesktop remoteDesktop;
  late List<PressKeysCommand> sent;
  late RemoteKeyboardCubit sut;

  setUpAll(() => registerFallbackValue(const ReadVolumeCommand()));

  setUp(() {
    remoteDesktop = _MockRemoteDesktop();
    sent = [];
    when(() => remoteDesktop.send(any())).thenAnswer((invocation) async {
      sent.add(invocation.positionalArguments.single as PressKeysCommand);
      return null;
    });
    sut = RemoteKeyboardCubit(remoteDesktop);
  });

  tearDown(() => sut.close());

  test(
    'given held modifiers when pressing keys then only the first combines',
    () async {
      // Given
      sut
        ..toggleModifier(KeyModifier.control)
        ..toggleModifier(KeyModifier.shift);

      // When
      await sut.press(KeyboardKey.t);
      await sut.press(KeyboardKey.enter);

      // Then
      expect(sent.map((command) => command.key), [
        KeyboardKey.t,
        KeyboardKey.enter,
      ]);
      expect(sent.first.modifiers, {KeyModifier.control, KeyModifier.shift});
      expect(sent.last.modifiers, isEmpty);
      expect(sut.state.heldModifiers, isEmpty);
    },
  );

  test('given a held modifier when tapped again then it is let go', () {
    // Given
    sut.toggleModifier(KeyModifier.alt);

    // When
    sut.toggleModifier(KeyModifier.alt);

    // Then
    expect(sut.state.heldModifiers, isEmpty);
  });

  test('given Super held when pressed alone then no key is sent', () async {
    // Given
    sut.toggleModifier(KeyModifier.meta);

    // When
    await sut.pressHeldModifiers();
    await sut.pressHeldModifiers();

    // Then
    expect(sent.single.modifiers, {KeyModifier.meta});
    expect(sent.single.key, isNull);
  });

  test(
    'given an unsupported computer when pressing then it is reported',
    () async {
      // Given
      when(() => remoteDesktop.send(any())).thenThrow(
        const ControlException(ControlErrorCode.keyboardUnavailable, 'wayland'),
      );

      // When
      await sut.press(KeyboardKey.escape);

      // Then
      expect(sut.state.failure, ControlErrorCode.keyboardUnavailable);
    },
  );
}
