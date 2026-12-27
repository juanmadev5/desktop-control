import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_button.dart';
import '../x11/x11_bindings.dart';
import '../x11/x11_connection.dart';
import 'pointer_service.dart';

/// Moves and clicks through XTEST. The display stays open because opening it
/// for each of the many movements per second would make the pointer lag.
class X11PointerService implements PointerService {
  X11PointerService();

  static const int _leftButton = 1;
  static const int _middleButton = 2;
  static const int _rightButton = 3;
  static const int _wheelUpButton = 4;
  static const int _wheelDownButton = 5;

  late final X11Connection _connection = X11Connection.open(
    ControlErrorCode.pointerUnavailable,
  );

  @override
  Future<void> moveBy(int deltaX, int deltaY) async {
    _connection.bindings
      ..fakeRelativeMotion(
        _connection.display,
        deltaX,
        deltaY,
        X11Argument.noDelay,
      )
      ..sync(_connection.display, X11Argument.keepEvents);
  }

  @override
  Future<void> click(PointerButton button) async {
    final buttonNumber = switch (button) {
      PointerButton.left => _leftButton,
      PointerButton.middle => _middleButton,
      PointerButton.right => _rightButton,
    };
    _press(buttonNumber);
    _connection.bindings.sync(_connection.display, X11Argument.keepEvents);
  }

  // X11 reports each notch of the wheel as a click of its own button.
  @override
  Future<void> scroll(int notches) async {
    final buttonNumber = notches > 0 ? _wheelDownButton : _wheelUpButton;
    for (var i = 0; i < notches.abs(); i++) {
      _press(buttonNumber);
    }
    _connection.bindings.sync(_connection.display, X11Argument.keepEvents);
  }

  void _press(int buttonNumber) => _connection.bindings
    ..fakeButtonEvent(
      _connection.display,
      buttonNumber,
      X11Argument.press,
      X11Argument.noDelay,
    )
    ..fakeButtonEvent(
      _connection.display,
      buttonNumber,
      X11Argument.release,
      X11Argument.noDelay,
    );
}
