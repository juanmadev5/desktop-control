import '../../../domain/models/keyboard_key.dart';

abstract interface class KeyboardService {
  /// Presses and releases [key] while [modifiers] are held, or only the
  /// modifiers when there is no key.
  Future<void> press(Set<KeyModifier> modifiers, KeyboardKey? key);
}
