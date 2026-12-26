import '../../../domain/models/control_exception.dart';
import '../../../domain/models/paired_host.dart';

sealed class RemoteSettingsState {
  const RemoteSettingsState();
}

class RemoteSettingsPaired extends RemoteSettingsState {
  const RemoteSettingsPaired(this.endpoint, {this.failure});

  final HostEndpoint endpoint;
  final ControlErrorCode? failure;
}

class RemoteSettingsUnpaired extends RemoteSettingsState {
  const RemoteSettingsUnpaired();
}
