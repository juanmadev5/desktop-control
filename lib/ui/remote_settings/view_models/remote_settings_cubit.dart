import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/paired_host_repository.dart';
import '../../../data/repositories/remote_desktop_repository.dart';
import '../../../domain/models/control_exception.dart';
import 'remote_settings_state.dart';

class RemoteSettingsCubit extends Cubit<RemoteSettingsState> {
  RemoteSettingsCubit(this._pairedHosts, this._remoteDesktop)
    : super(_initialState(_pairedHosts));

  final PairedHostRepository _pairedHosts;
  final RemoteDesktopRepository _remoteDesktop;

  static RemoteSettingsState _initialState(PairedHostRepository pairedHosts) {
    final host = pairedHosts.pairedHost;
    if (host == null) return const RemoteSettingsUnpaired();
    return RemoteSettingsPaired(host.endpoint);
  }

  Future<void> forgetHost() async {
    final current = state;
    if (current is! RemoteSettingsPaired) return;
    try {
      await _pairedHosts.forget();
      await _remoteDesktop.disconnect();
      _emitIfOpen(const RemoteSettingsUnpaired());
    } on ControlException catch (exception) {
      _emitIfOpen(
        RemoteSettingsPaired(current.endpoint, failure: exception.code),
      );
    }
  }

  void _emitIfOpen(RemoteSettingsState nextState) {
    if (!isClosed) emit(nextState);
  }
}
