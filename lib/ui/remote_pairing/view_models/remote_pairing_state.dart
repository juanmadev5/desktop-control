import '../../../domain/models/control_exception.dart';

sealed class RemotePairingState {
  const RemotePairingState();
}

class RemotePairingIdle extends RemotePairingState {
  const RemotePairingIdle();
}

class RemotePairingInProgress extends RemotePairingState {
  const RemotePairingInProgress();
}

class RemotePairingCompleted extends RemotePairingState {
  const RemotePairingCompleted();
}

class RemotePairingFailed extends RemotePairingState {
  const RemotePairingFailed(this.code);

  final ControlErrorCode code;
}
