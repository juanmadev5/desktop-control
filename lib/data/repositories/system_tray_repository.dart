import '../../domain/models/tray_menu.dart';
import '../services/system_tray/system_tray_service.dart';

abstract interface class SystemTrayRepository {
  /// Emits when the menu option that starts or stops the server is chosen.
  Stream<void> get serverToggles;

  Future<void> update(TrayMenu menu);
}

class NativeSystemTrayRepository implements SystemTrayRepository {
  const NativeSystemTrayRepository(this._systemTrayService);

  final SystemTrayService _systemTrayService;

  @override
  Stream<void> get serverToggles => _systemTrayService.serverToggles;

  @override
  Future<void> update(TrayMenu menu) => _systemTrayService.update(menu);
}
