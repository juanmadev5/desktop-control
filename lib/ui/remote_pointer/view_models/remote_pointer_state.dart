import '../../../domain/models/control_exception.dart';

sealed class RemotePointerState {
  const RemotePointerState();
}

class RemotePointerReady extends RemotePointerState {
  const RemotePointerReady();
}

class RemotePointerFailed extends RemotePointerState {
  const RemotePointerFailed(this.code);

  final ControlErrorCode code;
}
