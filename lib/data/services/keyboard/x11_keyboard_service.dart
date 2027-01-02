import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import '../linux/keysym.dart';
import '../x11/x11_bindings.dart';
import '../x11/x11_connection.dart';
import 'keyboard_service.dart';

/// Presses keys through XTEST. The display is opened for every press because
/// one kept open would go on using the layout that was active at the time.
class X11KeyboardService implements KeyboardService {
  const X11KeyboardService();

  static const int _noKeycode = 0;

  @override
  Future<void> press(Set<KeyModifier> modifiers, KeyboardKey? key) async {
    final connection = X11Connection.open(ControlErrorCode.keyboardUnavailable);
    try {
      // Every key is looked up first: failing halfway would leave some held.
      final keycodes = [
        for (final modifier in modifiers)
          _keycodeOf(connection, Keysym.ofModifier(modifier)),
        if (key != null) _keycodeOf(connection, Keysym.ofKey(key)),
      ];
      for (final keycode in keycodes) {
        connection.bindings.fakeKeyEvent(
          connection.display,
          keycode,
          X11Argument.press,
          X11Argument.noDelay,
        );
      }
      for (final keycode in keycodes.reversed) {
        connection.bindings.fakeKeyEvent(
          connection.display,
          keycode,
          X11Argument.release,
          X11Argument.noDelay,
        );
      }
      connection.bindings.sync(connection.display, X11Argument.keepEvents);
    } finally {
      connection.close();
    }
  }

  int _keycodeOf(X11Connection connection, int keysym) {
    final keycode = connection.bindings.keysymToKeycode(
      connection.display,
      keysym,
    );
    if (keycode == _noKeycode) {
      throw ControlException(
        ControlErrorCode.keyboardUnavailable,
        'The keyboard layout has no key for keysym $keysym',
      );
    }
    return keycode;
  }
}
