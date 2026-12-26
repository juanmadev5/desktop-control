import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';

class RemoteKeyboardState {
  const RemoteKeyboardState({this.heldModifiers = const {}, this.failure});

  /// Modifiers that will be combined with the next key.
  final Set<KeyModifier> heldModifiers;
  final ControlErrorCode? failure;
}
