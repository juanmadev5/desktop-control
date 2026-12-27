import 'dart:io';

import 'package:get_it/get_it.dart';

import '../data/repositories/desktop_repository.dart';
import '../data/repositories/host_identity_repository.dart';
import '../data/repositories/paired_device_repository.dart';
import '../data/repositories/pairing_code_repository.dart';
import '../data/repositories/remote_access_repository.dart';
import '../data/repositories/system_tray_repository.dart';
import '../data/services/browser_window/browser_window_service.dart';
import '../data/services/browser_window/unsupported_browser_window_service.dart';
import '../data/services/browser_window/windows_browser_window_service.dart';
import '../data/services/browser_window/x11_browser_window_service.dart';
import '../data/services/certificate/certificate_service.dart';
import '../data/services/default_browser/default_browser_service.dart';
import '../data/services/default_browser/linux_default_browser_service.dart';
import '../data/services/default_browser/windows_default_browser_service.dart';
import '../data/services/keyboard/keyboard_service.dart';
import '../data/services/keyboard/unsupported_keyboard_service.dart';
import '../data/services/keyboard/windows_keyboard_service.dart';
import '../data/services/keyboard/x11_keyboard_service.dart';
import '../data/services/network/control_server_service.dart';
import '../data/services/network/network_address_service.dart';
import '../data/services/pointer/pointer_service.dart';
import '../data/services/pointer/unsupported_pointer_service.dart';
import '../data/services/pointer/windows_pointer_service.dart';
import '../data/services/pointer/x11_pointer_service.dart';
import '../data/services/system_tray/system_tray_service.dart';
import '../data/services/text_input/text_input_service.dart';
import '../data/services/text_input/unsupported_text_input_service.dart';
import '../data/services/text_input/windows_text_input_service.dart';
import '../data/services/text_input/x11_text_input_service.dart';
import '../data/services/volume/linux_volume_service.dart';
import '../data/services/volume/volume_service.dart';
import '../data/services/volume/windows_volume_service.dart';
import '../domain/models/remote_request_handler.dart';
import '../domain/use_cases/handle_remote_request.dart';
import '../ui/host/view_models/host_cubit.dart';

const String _sessionTypeVariable = 'XDG_SESSION_TYPE';
const String _waylandSession = 'wayland';

void registerHostModule(GetIt locator) {
  locator
    ..registerLazySingleton<VolumeService>(_createVolumeService)
    ..registerLazySingleton<TextInputService>(_createTextInputService)
    ..registerLazySingleton<KeyboardService>(_createKeyboardService)
    ..registerLazySingleton<PointerService>(_createPointerService)
    ..registerLazySingleton<BrowserWindowService>(_createBrowserWindowService)
    ..registerLazySingleton<DefaultBrowserService>(_createDefaultBrowserService)
    ..registerLazySingleton<SystemTrayService>(ChannelSystemTrayService.new)
    ..registerLazySingleton<SystemTrayRepository>(
      () => NativeSystemTrayRepository(locator()),
    )
    ..registerLazySingleton<CertificateService>(
      SelfSignedCertificateService.new,
    )
    ..registerLazySingleton<NetworkAddressService>(
      SystemNetworkAddressService.new,
    )
    ..registerLazySingleton<ControlServerService>(
      () => TlsControlServerService(locator()),
    )
    ..registerLazySingleton<DesktopRepository>(
      () => LocalDesktopRepository(
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
      ),
    )
    ..registerLazySingleton<HostIdentityRepository>(
      () => SecureHostIdentityRepository(locator(), locator()),
    )
    ..registerLazySingleton<PairedDeviceRepository>(
      () => SecurePairedDeviceRepository(locator()),
    )
    ..registerLazySingleton<PairingCodeRepository>(
      InMemoryPairingCodeRepository.new,
    )
    ..registerLazySingleton<RemoteAccessRepository>(
      () => LanRemoteAccessRepository(locator(), locator(), locator()),
    )
    ..registerLazySingleton<RemoteRequestHandler>(
      () => HandleRemoteRequest(locator(), locator(), locator()),
    )
    ..registerFactory(
      () => HostCubit(
        identities: locator(),
        pairedDevices: locator(),
        pairingCodes: locator(),
        remoteAccess: locator(),
        requestHandler: locator(),
        systemTray: locator(),
      ),
    );
}

bool get _isWaylandSession =>
    Platform.environment[_sessionTypeVariable] == _waylandSession;

VolumeService _createVolumeService() {
  if (Platform.isWindows) return const WindowsVolumeService();
  return const LinuxVolumeService();
}

TextInputService _createTextInputService() {
  if (Platform.isWindows) return const WindowsTextInputService();
  if (_isWaylandSession) {
    return const UnsupportedTextInputService();
  }
  return const X11TextInputService();
}

KeyboardService _createKeyboardService() {
  if (Platform.isWindows) return const WindowsKeyboardService();
  if (_isWaylandSession) return const UnsupportedKeyboardService();
  return const X11KeyboardService();
}

PointerService _createPointerService() {
  if (Platform.isWindows) return const WindowsPointerService();
  if (_isWaylandSession) return const UnsupportedPointerService();
  return X11PointerService();
}

DefaultBrowserService _createDefaultBrowserService() {
  if (Platform.isWindows) return const WindowsDefaultBrowserService();
  return LinuxDefaultBrowserService();
}

BrowserWindowService _createBrowserWindowService() {
  if (Platform.isWindows) return const WindowsBrowserWindowService();
  if (_isWaylandSession) return const UnsupportedBrowserWindowService();
  return const X11BrowserWindowService();
}
