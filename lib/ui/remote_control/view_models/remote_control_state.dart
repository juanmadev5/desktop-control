import '../../../domain/models/control_exception.dart';
import '../../../domain/models/volume_state.dart';

sealed class RemoteControlState {
  const RemoteControlState();
}

class RemoteControlConnecting extends RemoteControlState {
  const RemoteControlConnecting();
}

class RemoteControlDisconnected extends RemoteControlState {
  const RemoteControlDisconnected(this.code);

  final ControlErrorCode code;
}

class RemoteControlUnpaired extends RemoteControlState {
  const RemoteControlUnpaired();
}

class RemoteControlConnected extends RemoteControlState {
  const RemoteControlConnected({
    required this.hostName,
    this.volume,
    this.isSendingText = false,
    this.failure,
  });

  final String hostName;

  /// Null while the computer has no controllable output.
  final VolumeState? volume;
  final bool isSendingText;
  final ControlErrorCode? failure;
}
