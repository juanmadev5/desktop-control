import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_button.dart';
import '../wayland/remote_desktop_session.dart';
import 'pointer_service.dart';

class WaylandPointerService implements PointerService {
  const WaylandPointerService(this._session);

  // The names the kernel gives to the buttons: BTN_LEFT and the next ones.
  static const int _leftButton = 0x110;
  static const int _rightButton = 0x111;
  static const int _middleButton = 0x112;
  static const ControlErrorCode _failureCode =
      ControlErrorCode.pointerUnavailable;

  final RemoteDesktopSession _session;

  @override
  Future<void> moveBy(int deltaX, int deltaY) =>
      _session.movePointer(deltaX, deltaY, _failureCode);

  @override
  Future<void> click(PointerButton button) =>
      _session.clickButton(switch (button) {
        PointerButton.left => _leftButton,
        PointerButton.middle => _middleButton,
        PointerButton.right => _rightButton,
      }, _failureCode);

  @override
  Future<void> scroll(int notches) => _session.turnWheel(notches, _failureCode);
}
