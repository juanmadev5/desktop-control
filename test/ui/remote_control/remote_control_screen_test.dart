import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:desktop_control/domain/models/browser_action.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:desktop_control/domain/models/pointer_button.dart';
import 'package:desktop_control/domain/models/video_site.dart';
import 'package:desktop_control/domain/models/volume_state.dart';
import 'package:desktop_control/l10n/generated/app_localizations.dart';
import 'package:desktop_control/ui/remote_browser/view_models/remote_browser_cubit.dart';
import 'package:desktop_control/ui/remote_browser/view_models/remote_browser_state.dart';
import 'package:desktop_control/ui/remote_control/view_models/remote_control_cubit.dart';
import 'package:desktop_control/ui/remote_control/view_models/remote_control_state.dart';
import 'package:desktop_control/ui/remote_control/widgets/remote_control_screen.dart';
import 'package:desktop_control/ui/remote_keyboard/view_models/remote_keyboard_cubit.dart';
import 'package:desktop_control/ui/remote_keyboard/view_models/remote_keyboard_state.dart';
import 'package:desktop_control/ui/remote_pointer/view_models/remote_pointer_cubit.dart';
import 'package:desktop_control/ui/remote_pointer/view_models/remote_pointer_state.dart';
import 'package:desktop_control/ui/remote_pointer/widgets/pointer_buttons.dart';
import 'package:desktop_control/ui/remote_pointer/widgets/scroll_wheel.dart';
import 'package:desktop_control/ui/remote_pointer/widgets/touchpad.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemotePointerCubit extends MockCubit<RemotePointerState>
    implements RemotePointerCubit {}

class _MockRemoteBrowserCubit extends MockCubit<RemoteBrowserState>
    implements RemoteBrowserCubit {}

class _MockRemoteKeyboardCubit extends MockCubit<RemoteKeyboardState>
    implements RemoteKeyboardCubit {}

class _MockRemoteControlCubit extends MockCubit<RemoteControlState>
    implements RemoteControlCubit {}

void main() {
  late _MockRemoteControlCubit cubit;
  late _MockRemotePointerCubit pointerCubit;
  late _MockRemoteKeyboardCubit keyboardCubit;
  late _MockRemoteBrowserCubit browserCubit;

  setUpAll(() {
    registerFallbackValue(BrowserAction.back);
    registerFallbackValue(VideoSite.youtube);
    registerFallbackValue(VideoAction.playPause);
    registerFallbackValue(KeyboardKey.a);
    registerFallbackValue(Offset.zero);
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    cubit = _MockRemoteControlCubit();
    pointerCubit = _MockRemotePointerCubit();
    keyboardCubit = _MockRemoteKeyboardCubit();
    browserCubit = _MockRemoteBrowserCubit();
    when(() => browserCubit.state).thenReturn(const RemoteBrowserState());
    when(() => keyboardCubit.state).thenReturn(const RemoteKeyboardState());
    when(() => pointerCubit.state).thenReturn(const RemotePointerReady());
    when(() => cubit.state).thenReturn(
      RemoteControlConnected(
        hostName: 'PC',
        volume: VolumeState(level: 35, isMuted: false),
      ),
    );
  });

  Future<void> pumpScreen(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<RemoteControlCubit>.value(value: cubit),
            BlocProvider<RemotePointerCubit>.value(value: pointerCubit),
            BlocProvider<RemoteKeyboardCubit>.value(value: keyboardCubit),
            BlocProvider<RemoteBrowserCubit>.value(value: browserCubit),
          ],
          child: const RemoteControlScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openMode(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(844, 390), Size(1024, 1366)]) {
    testWidgets('given a $size screen when using media then it fits', (
      tester,
    ) async {
      // Given
      when(() => cubit.pressMediaKey(any())).thenAnswer((_) async {});
      await pumpScreen(tester, size);
      await openMode(tester, 'Multimedia');

      // When
      for (final label in ['Anterior', 'Reproducir o pausar', 'Siguiente']) {
        await tester.tap(find.byTooltip(label));
      }

      // Then
      verifyInOrder([
        () => cubit.pressMediaKey(KeyboardKey.mediaPrevious),
        () => cubit.pressMediaKey(KeyboardKey.mediaPlayPause),
        () => cubit.pressMediaKey(KeyboardKey.mediaNext),
      ]);
      expect(find.text('35 %'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('given a $size screen when using a video site then it fits', (
      tester,
    ) async {
      // Given
      final sent = <String>[];
      when(() => cubit.controlVideo(any(), any())).thenAnswer((call) async {
        final site = call.positionalArguments.first as VideoSite;
        final action = call.positionalArguments.last as VideoAction;
        sent.add('${site.name} ${action.name}');
      });
      when(() => cubit.openVideoSite(any())).thenAnswer((_) async {});
      await pumpScreen(tester, size);
      await openMode(tester, 'Multimedia');
      Future<void> tapOn(Finder button) async {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      // When
      await tapOn(find.text('YouTube'));
      for (final tooltip in [
        'Retroceder 10 segundos',
        'Reproducir o pausar',
        'Avanzar 10 segundos',
      ]) {
        await tapOn(find.byTooltip(tooltip));
      }
      for (final label in [
        'Anterior',
        'Subtítulos',
        'Siguiente',
        'Más lento',
        'Completa',
        'Más rápido',
        'Abrir YouTube',
      ]) {
        await tapOn(find.text(label));
      }
      await tapOn(find.text('Netflix'));
      await tapOn(find.text('Saltar intro'));

      // Then
      expect(sent, [
        'youtube rewind',
        'youtube playPause',
        'youtube forward',
        'youtube previous',
        'youtube toggleCaptions',
        'youtube next',
        'youtube slower',
        'youtube toggleFullScreen',
        'youtube faster',
        'netflix skipIntro',
      ]);
      verify(() => cubit.openVideoSite(VideoSite.youtube)).called(1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('given a $size screen when using the browser then it fits', (
      tester,
    ) async {
      // Given
      final actions = <BrowserAction>[];
      when(() => browserCubit.run(any())).thenAnswer(
        (invocation) async =>
            actions.add(invocation.positionalArguments.single as BrowserAction),
      );
      when(() => browserCubit.open('hola')).thenAnswer((_) async => true);
      await pumpScreen(tester, size);
      await openMode(tester, 'Navegador');

      // When
      await tester.enterText(find.byType(TextField).hitTestable(), 'hola');
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      for (final label in [
        'Atrás',
        'Recargar',
        'Adelante',
        'Anterior',
        'Siguiente',
        'Nueva',
        'Reabrir',
        'Cerrar',
        'Alejar',
        '100 %',
        'Acercar',
        'Completa',
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
      }

      // Then
      verify(() => browserCubit.open('hola')).called(1);
      expect(find.text('hola'), findsNothing);
      expect(actions, [
        BrowserAction.back,
        BrowserAction.reload,
        BrowserAction.forward,
        BrowserAction.previousTab,
        BrowserAction.nextTab,
        BrowserAction.newTab,
        BrowserAction.reopenTab,
        BrowserAction.closeTab,
        BrowserAction.zoomOut,
        BrowserAction.resetZoom,
        BrowserAction.zoomIn,
        BrowserAction.toggleFullScreen,
      ]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('given a $size screen when using the keyboard then it fits', (
      tester,
    ) async {
      // Given
      when(() => keyboardCubit.state).thenReturn(
        const RemoteKeyboardState(heldModifiers: {KeyModifier.meta}),
      );
      when(() => keyboardCubit.press(any())).thenAnswer((_) async {});
      when(keyboardCubit.pressHeldModifiers).thenAnswer((_) async {});
      await pumpScreen(tester, size);
      await openMode(tester, 'Teclado');
      Future<void> tapText(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      // When
      await tapText('Ctrl');
      await tapText('Pulsar sola');
      await tapText('Supr');
      await tapText('A–Z 0–9');
      await tapText('C');
      await tapText('F1–F12');
      await tapText('F4');

      // Then
      verifyInOrder([
        () => keyboardCubit.toggleModifier(KeyModifier.control),
        () => keyboardCubit.pressHeldModifiers(),
        () => keyboardCubit.press(KeyboardKey.delete),
        () => keyboardCubit.press(KeyboardKey.c),
        () => keyboardCubit.press(KeyboardKey.f4),
      ]);
      expect(find.text('Super + …'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('given the volume when stepping then it changes by two', (
    tester,
  ) async {
    // Given
    when(() => cubit.stepLevel(any())).thenAnswer((_) async {});
    await pumpScreen(tester, const Size(390, 844));
    await openMode(tester, 'Multimedia');

    // When
    await tester.tap(find.byTooltip('Subir volumen'));
    await tester.tap(find.byTooltip('Bajar volumen'));

    // Then
    verifyInOrder([() => cubit.stepLevel(2), () => cubit.stepLevel(-2)]);
  });

  testWidgets('given a finger on the slider when the computer answers late '
      'then it stays under the finger', (tester) async {
    // Given
    final states = StreamController<RemoteControlState>();
    addTearDown(states.close);
    whenListen(cubit, states.stream, initialState: cubit.state);
    when(() => cubit.setLevel(any())).thenAnswer((_) async {});
    await pumpScreen(tester, const Size(390, 844));
    await openMode(tester, 'Multimedia');
    double position() => tester.widget<Slider>(find.byType(Slider)).value;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(30, 0));
    await gesture.moveBy(const Offset(0.4, 0));
    await tester.pump();
    final fingerPosition = position();

    // When
    states.add(
      RemoteControlConnected(
        hostName: 'PC',
        volume: VolumeState(level: 5, isMuted: false),
      ),
    );
    await tester.pump();

    // Then
    expect(position(), fingerPosition);
    expect(fingerPosition, isNot(fingerPosition.roundToDouble()));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(position(), 5);
  });

  testWidgets('given system bars when using the mouse then no space is lost', (
    tester,
  ) async {
    // Given
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 48);

    // When
    await pumpScreen(tester, const Size(390, 844));

    // Then
    final top = tester.getBottomLeft(find.byType(AppBar)).dy;
    final bottom = tester.getTopLeft(find.byType(NavigationBar)).dy;
    expect(tester.getTopLeft(find.byType(Touchpad)).dy, top + 16);
    expect(tester.getBottomLeft(find.byType(PointerButtons)).dy, bottom - 16);
  });

  testWidgets('given a half-written text when rotating then it is kept', (
    tester,
  ) async {
    // Given
    await pumpScreen(tester, const Size(390, 844));
    await openMode(tester, 'Teclado');
    await tester.enterText(find.byType(TextField), 'hola');

    // When
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();

    // Then
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('hola'), findsOneWidget);
  });

  testWidgets('given a typed text when it is accepted then the field clears', (
    tester,
  ) async {
    // Given
    when(() => cubit.sendText('hola')).thenAnswer((_) async => true);
    await pumpScreen(tester, const Size(390, 844));
    await openMode(tester, 'Teclado');

    // When
    await tester.enterText(find.byType(TextField), 'hola');
    await tester.pump();
    await tester.tap(find.byTooltip('Escribir'));
    await tester.pumpAndSettle();

    // Then
    expect(find.text('hola'), findsNothing);
  });

  testWidgets('given a typed text when it is rejected then it is kept', (
    tester,
  ) async {
    // Given
    when(() => cubit.sendText('hola')).thenAnswer((_) async => false);
    await pumpScreen(tester, const Size(390, 844));
    await openMode(tester, 'Teclado');

    // When
    await tester.enterText(find.byType(TextField), 'hola');
    await tester.pump();
    await tester.tap(find.byTooltip('Escribir'));
    await tester.pumpAndSettle();

    // Then
    expect(find.text('hola'), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(844, 390), Size(1024, 1366)]) {
    testWidgets('given a $size screen when using the mouse then it fits', (
      tester,
    ) async {
      // Given
      await pumpScreen(tester, size);

      // When
      await tester.tap(find.text('Mouse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Clic izquierdo'));
      await tester.tap(find.byTooltip('Clic central'));
      await tester.tap(find.byTooltip('Clic derecho'));

      // Then
      verifyInOrder([
        () => pointerCubit.click(PointerButton.left),
        () => pointerCubit.click(PointerButton.middle),
        () => pointerCubit.click(PointerButton.right),
      ]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('given the touchpad when sliding then it moves without a click', (
    tester,
  ) async {
    // Given
    await pumpScreen(tester, const Size(390, 844));
    await tester.tap(find.text('Mouse'));
    await tester.pumpAndSettle();

    // When
    await tester.drag(find.byType(Touchpad), const Offset(60, 0));

    // Then
    verify(() => pointerCubit.move(any(), any())).called(greaterThan(0));
    verifyNever(() => pointerCubit.click(PointerButton.left));
  });

  testWidgets('given the touchpad when tapping then it clicks', (tester) async {
    // Given
    await pumpScreen(tester, const Size(390, 844));
    await tester.tap(find.text('Mouse'));
    await tester.pumpAndSettle();

    // When
    await tester.tap(find.byType(Touchpad));

    // Then
    verify(() => pointerCubit.click(PointerButton.left)).called(1);
  });

  testWidgets('given the wheel when sliding then it turns by notches', (
    tester,
  ) async {
    // Given
    final turned = <int>[];
    when(() => pointerCubit.scroll(any())).thenAnswer(
      (invocation) => turned.add(invocation.positionalArguments.single as int),
    );
    await pumpScreen(tester, const Size(390, 844));
    await tester.tap(find.text('Mouse'));
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ScrollWheel)),
    );

    // When
    await gesture.moveBy(const Offset(0, 10));
    await gesture.moveBy(const Offset(0, 40));
    await gesture.moveBy(const Offset(0, -80));
    await gesture.up();

    // Then
    expect(turned, [2, -3]);
    verifyNever(() => pointerCubit.move(any(), any()));
  });
}
