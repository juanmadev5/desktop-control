import 'package:bloc_test/bloc_test.dart';
import 'package:desktop_control/domain/models/tray_menu.dart';
import 'package:desktop_control/l10n/generated/app_localizations.dart';
import 'package:desktop_control/ui/host/view_models/host_cubit.dart';
import 'package:desktop_control/ui/host/view_models/host_state.dart';
import 'package:desktop_control/ui/host/widgets/host_tray_menu.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockHostCubit extends MockCubit<HostState> implements HostCubit {}

void main() {
  const emptyMenu = TrayMenu(
    tooltip: '',
    openLabel: '',
    toggleServerLabel: '',
    quitLabel: '',
  );

  setUpAll(() => registerFallbackValue(emptyMenu));

  testWidgets('given the tray when the server stops then its option changes', (
    tester,
  ) async {
    // Given
    final cubit = _MockHostCubit();
    final menus = <TrayMenu>[];
    whenListen(
      cubit,
      Stream<HostState>.value(const HostStopped()),
      initialState: const HostStarting(),
    );
    when(() => cubit.updateTray(any())).thenAnswer(
      (invocation) async =>
          menus.add(invocation.positionalArguments.single as TrayMenu),
    );

    // When
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<HostCubit>.value(
          value: cubit,
          child: const HostTrayMenu(child: SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Then
    expect(menus.first.toggleServerLabel, 'Detener servidor');
    expect(
      menus.last,
      const TrayMenu(
        tooltip: 'Desktop Control: Detenido',
        openLabel: 'Abrir Desktop Control',
        toggleServerLabel: 'Iniciar servidor',
        quitLabel: 'Cerrar servidor y salir',
      ),
    );
  });
}
