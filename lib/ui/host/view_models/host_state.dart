import '../../../domain/models/control_exception.dart';
import '../../../domain/models/paired_device.dart';
import '../../../domain/models/paired_host.dart';

sealed class HostState {
  const HostState();
}

class HostStarting extends HostState {
  const HostStarting();
}

class HostUnavailable extends HostState {
  const HostUnavailable(this.code);

  final ControlErrorCode code;
}

class HostStopped extends HostState {
  const HostStopped();
}

class HostRunning extends HostState {
  const HostRunning({
    required this.endpoint,
    required this.devices,
    required this.connectedDeviceIds,
    this.pairingLink,
    this.failure,
  });

  final HostEndpoint endpoint;
  final List<PairedDevice> devices;
  final Set<String> connectedDeviceIds;
  final String? pairingLink;
  final ControlErrorCode? failure;
}
