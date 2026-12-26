import 'package:desktop_control/data/repositories/paired_host_repository.dart';
import 'package:desktop_control/data/repositories/pointer_preferences_repository.dart';
import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/pointer_preferences.dart';
import 'package:desktop_control/l10n/generated/app_localizations.dart';
import 'package:desktop_control/ui/remote_settings/view_models/pointer_settings_cubit.dart';
import 'package:desktop_control/ui/remote_settings/view_models/remote_settings_cubit.dart';
import 'package:desktop_control/ui/remote_settings/widgets/remote_settings_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockPairedHosts extends Mock implements PairedHostRepository {}

class _MockRemoteDesktop extends Mock implements RemoteDesktopRepository {}

class _MockPointerPreferences extends Mock
    implements PointerPreferencesRepository {}

void main() {
  late _MockPointerPreferences pointerPreferences;
  late _MockPairedHosts pairedHosts;
  late _MockRemoteDesktop remoteDesktop;

  setUpAll(() => registerFallbackValue(PointerPreferences()));

  setUp(() {
    remoteDesktop = _MockRemoteDesktop();
    pairedHosts = _MockPairedHosts();
    when(() => pairedHosts.pairedHost).thenReturn(
      PairedHost(
        endpoint: HostEndpoint(
          name: 'PC',
          addresses: const ['10.0.0.2'],
          port: 1,
          fingerprint: 'ab' * 32,
        ),
        credential: const DeviceCredential(deviceId: 'id', token: 'token'),
      ),
    );
    pointerPreferences = _MockPointerPreferences();
    when(() => pointerPreferences.preferences)
        .thenReturn(PointerPreferences(sensitivity: 150, acceleration: 50));
    when(() => pointerPreferences.save(any())).thenAnswer((_) async {});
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
            BlocProvider(
              create: (_) => RemoteSettingsCubit(pairedHosts, remoteDesktop),
            ),
            BlocProvider(
              create: (_) => PointerSettingsCubit(pointerPreferences),
            ),
          ],
          child: const RemoteSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(320, 568), Size(844, 390)]) {
    testWidgets('given a $size screen when a slider moves then it is saved', (
      tester,
    ) async {
      // Given
      await pumpScreen(tester, size);
      expect(find.text('150 %'), findsOneWidget);
      expect(find.text('50 %'), findsOneWidget);

      // When
      await tester.drag(find.byType(Slider).last, const Offset(-600, 0));
      await tester.pumpAndSettle();

      // Then
      verify(
        () => pointerPreferences.save(
          PointerPreferences(sensitivity: 150, acceleration: 0),
        ),
      ).called(1);
      expect(find.text('0 %'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('given an accidental tap when cancelling then it stays paired', (
    tester,
  ) async {
    // Given
    await pumpScreen(tester, const Size(390, 844));
    await tester.ensureVisible(find.text('Desemparejar este ordenador'));
    await tester.pumpAndSettle();

    // When
    await tester.tap(find.text('Desemparejar este ordenador'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    // Then
    verifyNever(pairedHosts.forget);
    expect(find.text('Desemparejar este ordenador'), findsOneWidget);
  });
}
