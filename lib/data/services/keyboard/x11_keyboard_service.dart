import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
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
          _keycodeOf(connection, _modifierKeysym(modifier)),
        if (key != null) _keycodeOf(connection, _keysym(key)),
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

  int _modifierKeysym(KeyModifier modifier) => switch (modifier) {
    KeyModifier.control => 0xFFE3,
    KeyModifier.alt => 0xFFE9,
    KeyModifier.shift => 0xFFE1,
    KeyModifier.meta => 0xFFEB,
  };

  int _keysym(KeyboardKey key) => switch (key) {
    KeyboardKey.escape => 0xFF1B,
    KeyboardKey.tab => 0xFF09,
    KeyboardKey.enter => 0xFF0D,
    KeyboardKey.space => 0x20,
    KeyboardKey.backspace => 0xFF08,
    KeyboardKey.insert => 0xFF63,
    KeyboardKey.delete => 0xFFFF,
    KeyboardKey.home => 0xFF50,
    KeyboardKey.end => 0xFF57,
    KeyboardKey.pageUp => 0xFF55,
    KeyboardKey.pageDown => 0xFF56,
    KeyboardKey.arrowUp => 0xFF52,
    KeyboardKey.arrowDown => 0xFF54,
    KeyboardKey.arrowLeft => 0xFF51,
    KeyboardKey.arrowRight => 0xFF53,
    KeyboardKey.printScreen => 0xFF61,
    KeyboardKey.mediaPlayPause => 0x1008FF14,
    KeyboardKey.mediaNext => 0x1008FF17,
    KeyboardKey.mediaPrevious => 0x1008FF16,
    KeyboardKey.numpadAdd => 0xFFAB,
    KeyboardKey.numpadSubtract => 0xFFAD,
    KeyboardKey.f1 => 0xFFBE,
    KeyboardKey.f2 => 0xFFBF,
    KeyboardKey.f3 => 0xFFC0,
    KeyboardKey.f4 => 0xFFC1,
    KeyboardKey.f5 => 0xFFC2,
    KeyboardKey.f6 => 0xFFC3,
    KeyboardKey.f7 => 0xFFC4,
    KeyboardKey.f8 => 0xFFC5,
    KeyboardKey.f9 => 0xFFC6,
    KeyboardKey.f10 => 0xFFC7,
    KeyboardKey.f11 => 0xFFC8,
    KeyboardKey.f12 => 0xFFC9,
    // Letters, digits and signs have their own character code as keysym.
    KeyboardKey(:final character?) => character.codeUnitAt(0),
    _ => throw ControlException(
      ControlErrorCode.keyboardUnavailable,
      'The key ${key.name} has no keysym on X11',
    ),
  };
}
