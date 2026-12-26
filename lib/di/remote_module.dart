import 'package:device_info_plus/device_info_plus.dart';
import 'package:get_it/get_it.dart';

import '../data/repositories/paired_host_repository.dart';
import '../data/repositories/pointer_preferences_repository.dart';
import '../data/repositories/remote_desktop_repository.dart';
import '../data/services/network/control_client_service.dart';
import '../data/services/network/device_name_service.dart';
import '../ui/remote_browser/view_models/remote_browser_cubit.dart';
import '../ui/remote_control/view_models/remote_control_cubit.dart';
import '../ui/remote_keyboard/view_models/remote_keyboard_cubit.dart';
import '../ui/remote_pairing/view_models/remote_pairing_cubit.dart';
import '../ui/remote_pointer/view_models/remote_pointer_cubit.dart';
import '../ui/remote_settings/view_models/pointer_settings_cubit.dart';
import '../ui/remote_settings/view_models/remote_settings_cubit.dart';

void registerRemoteModule(GetIt locator) {
  locator
    ..registerLazySingleton<ControlClientService>(
      PinnedControlClientService.new,
    )
    ..registerLazySingleton<DeviceNameService>(
      () => AndroidDeviceNameService(DeviceInfoPlugin()),
    )
    ..registerLazySingleton<PairedHostRepository>(
      () => SecurePairedHostRepository(locator(), locator(), locator()),
    )
    ..registerLazySingleton<PointerPreferencesRepository>(
      () => StoredPointerPreferencesRepository(locator()),
    )
    ..registerLazySingleton<RemoteDesktopRepository>(
      () => LanRemoteDesktopRepository(locator()),
    )
    ..registerFactory(() => RemotePairingCubit(locator()))
    ..registerFactory(() => RemoteControlCubit(locator(), locator()))
    ..registerFactory(() => RemoteKeyboardCubit(locator()))
    ..registerFactory(() => RemoteBrowserCubit(locator()))
    ..registerFactory(() => RemotePointerCubit(locator(), locator()))
    ..registerFactory(() => PointerSettingsCubit(locator()))
    ..registerFactory(() => RemoteSettingsCubit(locator(), locator()));
}
