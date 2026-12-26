import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_button.dart';
import 'pointer_service.dart';

/// Used on Wayland, whose compositors do not let X11 clients move the pointer.
class UnsupportedPointerService implements PointerService {
  const UnsupportedPointerService();

  @override
  Future<void> moveBy(int deltaX, int deltaY) async => throw _unsupported;

  @override
  Future<void> click(PointerButton button) async => throw _unsupported;

  @override
  Future<void> scroll(int notches) async => throw _unsupported;

  static const ControlException _unsupported = ControlException(
    ControlErrorCode.pointerUnavailable,
    'Pointer control is not supported on this desktop session',
  );
}
