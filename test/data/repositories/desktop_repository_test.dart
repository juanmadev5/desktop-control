import 'dart:async';

import 'package:desktop_control/data/repositories/desktop_repository.dart';
import 'package:desktop_control/data/services/browser_window/browser_window_service.dart';
import 'package:desktop_control/data/services/default_browser/default_browser_service.dart';
import 'package:desktop_control/data/services/keyboard/keyboard_service.dart';
import 'package:desktop_control/data/services/pointer/pointer_service.dart';
import 'package:desktop_control/data/services/text_input/text_input_service.dart';
import 'package:desktop_control/data/services/volume/volume_service.dart';
import 'package:desktop_control/domain/models/browser_action.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:desktop_control/domain/models/video_site.dart';
import 'package:desktop_control/domain/models/volume_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/matchers.dart';

class _MockVolume extends Mock implements VolumeService {}

class _MockTextInput extends Mock implements TextInputService {}

class _MockKeyboard extends Mock implements KeyboardService {}

class _MockPointer extends Mock implements PointerService {}

class _MockBrowserWindow extends Mock implements BrowserWindowService {}

class _MockDefaultBrowser extends Mock implements DefaultBrowserService {}

void main() {
  const control = {KeyModifier.control};
  late _MockVolume volume;
  late _MockTextInput textInput;
  late _MockKeyboard keyboard;
  late _MockBrowserWindow browserWindow;
  late _MockDefaultBrowser defaultBrowser;
  late LocalDesktopRepository sut;

  setUpAll(() {
    registerFallbackValue(<KeyModifier>{});
    registerFallbackValue(Uri());
  });

  setUp(() {
    volume = _MockVolume();
    textInput = _MockTextInput();
    keyboard = _MockKeyboard();
    browserWindow = _MockBrowserWindow();
    defaultBrowser = _MockDefaultBrowser();
    when(() => defaultBrowser.open(any())).thenAnswer((_) async {});
    when(() => keyboard.press(any(), any())).thenAnswer((_) async {});
    when(() => textInput.typeText(any())).thenAnswer((_) async {});
    when(browserWindow.focus).thenAnswer((_) async {});
    sut = LocalDesktopRepository(
      volume,
      textInput,
      keyboard,
      _MockPointer(),
      browserWindow,
      defaultBrowser,
    );
  });

  const steps = [
    (level: 50, delta: 2, expected: 52),
    (level: 50, delta: -2, expected: 48),
    (level: 99, delta: 2, expected: 100),
    (level: 1, delta: -2, expected: 0),
  ];
  for (final (:level, :delta, :expected) in steps) {
    test(
      'given level $level when changing it by $delta then it is $expected',
      () async {
        // Given
        when(volume.readVolume)
            .thenAnswer((_) async => VolumeState(level: level, isMuted: false));
        when(() => volume.setLevel(any())).thenAnswer((_) async {});

        // When
        await sut.changeLevel(delta);

        // Then
        verify(() => volume.setLevel(expected)).called(1);
      },
    );
  }

  test(
    'given a text being typed when a key is pressed then it waits',
    () async {
      // Given
      final typing = Completer<void>();
      when(() => textInput.typeText('text')).thenAnswer((_) => typing.future);

      // When
      unawaited(sut.typeText('text'));
      final press = sut.pressKeys(control, KeyboardKey.a);
      await pumpEventQueue();

      // Then
      verifyNever(() => keyboard.press(any(), any()));
      typing.complete();
      await press;
      verify(() => keyboard.press(control, KeyboardKey.a)).called(1);
    },
  );

  test(
    'given no open browser when closing a tab then no key is pressed',
    () async {
      // Given
      when(browserWindow.focus).thenThrow(
        const ControlException(ControlErrorCode.browserUnavailable, 'none'),
      );

      // When
      final closing = sut.controlBrowser(BrowserAction.closeTab);

      // Then
      await expectLater(
        closing,
        throwsControlException(ControlErrorCode.browserUnavailable),
      );
      verifyNever(() => keyboard.press(any(), any()));
    },
  );

  test('given another page in front when controlling a video then no key is '
      'pressed', () async {
    // Given
    when(() => browserWindow.focus(pageTitle: any(named: 'pageTitle')))
        .thenThrow(
          const ControlException(ControlErrorCode.videoSiteUnavailable, 'none'),
        );

    // When
    final playing = sut.controlVideo(VideoSite.youtube, VideoAction.playPause);

    // Then
    await expectLater(
      playing,
      throwsControlException(ControlErrorCode.videoSiteUnavailable),
    );
    verifyNever(() => keyboard.press(any(), any()));
  });

  test('given an open browser when opening an address then it is typed in a '
      'new tab', () async {
    // When
    await sut.openInBrowser('example.com');

    // Then
    verifyInOrder([
      browserWindow.focus,
      () => keyboard.press(control, KeyboardKey.t),
      () => keyboard.press(control, KeyboardKey.l),
      () => textInput.typeText('example.com'),
      () => keyboard.press(const {}, KeyboardKey.delete),
      () => keyboard.press(const {}, KeyboardKey.enter),
    ]);
    verifyNever(() => defaultBrowser.open(any()));
  });

  test('given no open browser when opening an address then the default one '
      'opens it and no key is pressed', () async {
    // Given
    when(browserWindow.focus).thenThrow(
      const ControlException(ControlErrorCode.browserUnavailable, 'none'),
    );

    // When
    await sut.openInBrowser('youtube.com');

    // Then
    verify(() => defaultBrowser.open(Uri.parse('https://youtube.com')))
        .called(1);
    verifyNever(() => keyboard.press(any(), any()));
    verifyNever(() => textInput.typeText(any()));
  });
}
