import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import 'keyboard_service.dart';

/// Used on Wayland, whose compositors do not let X11 clients press keys.
class UnsupportedKeyboardService implements KeyboardService {
  const UnsupportedKeyboardService();

  @override
  Future<void> press(Set<KeyModifier> modifiers, KeyboardKey? key) async =>
      throw const ControlException(
        ControlErrorCode.keyboardUnavailable,
        'Pressing keys is not supported on this desktop session',
      );
}
