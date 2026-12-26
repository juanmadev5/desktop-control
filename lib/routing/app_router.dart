import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../ui/host/view_models/host_cubit.dart';
import '../ui/host/widgets/host_screen.dart';
import '../ui/host/widgets/host_tray_menu.dart';
import '../ui/remote_browser/view_models/remote_browser_cubit.dart';
import '../ui/remote_control/view_models/remote_control_cubit.dart';
import '../ui/remote_control/widgets/remote_control_screen.dart';
import '../ui/remote_keyboard/view_models/remote_keyboard_cubit.dart';
import '../ui/remote_pairing/view_models/remote_pairing_cubit.dart';
import '../ui/remote_pairing/widgets/remote_pairing_screen.dart';
import '../ui/remote_pointer/view_models/remote_pointer_cubit.dart';
import '../ui/remote_settings/view_models/pointer_settings_cubit.dart';
import '../ui/remote_settings/view_models/remote_settings_cubit.dart';
import '../ui/remote_settings/widgets/remote_settings_screen.dart';
import 'app_routes.dart';

GoRouter createHostRouter(GetIt locator) => GoRouter(
  initialLocation: AppRoutes.host,
  routes: [
    GoRoute(
      path: AppRoutes.host,
      builder: (_, _) => BlocProvider(
        create: (_) {
          final cubit = locator<HostCubit>();
          unawaited(cubit.start());
          return cubit;
        },
        child: const HostTrayMenu(child: HostScreen()),
      ),
    ),
  ],
);

GoRouter createRemoteRouter(GetIt locator, {required bool isPaired}) =>
    GoRouter(
      initialLocation: isPaired ? AppRoutes.control : AppRoutes.pairing,
      routes: [
        GoRoute(
          path: AppRoutes.pairing,
          builder: (_, _) => BlocProvider(
            create: (_) => locator<RemotePairingCubit>(),
            child: const RemotePairingScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.control,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) {
                  final cubit = locator<RemoteControlCubit>();
                  unawaited(cubit.connect());
                  return cubit;
                },
              ),
              BlocProvider(create: (_) => locator<RemotePointerCubit>()),
              BlocProvider(create: (_) => locator<RemoteKeyboardCubit>()),
              BlocProvider(create: (_) => locator<RemoteBrowserCubit>()),
            ],
            child: const RemoteControlScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => locator<RemoteSettingsCubit>()),
              BlocProvider(create: (_) => locator<PointerSettingsCubit>()),
            ],
            child: const RemoteSettingsScreen(),
          ),
        ),
      ],
    );
