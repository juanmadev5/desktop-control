import '../../../domain/models/control_exception.dart';

class RemoteBrowserState {
  const RemoteBrowserState({this.isOpening = false, this.failure});

  final bool isOpening;
  final ControlErrorCode? failure;
}
