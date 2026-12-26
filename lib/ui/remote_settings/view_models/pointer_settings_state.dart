import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_preferences.dart';

class PointerSettingsState {
  const PointerSettingsState(this.preferences, {this.failure});

  final PointerPreferences preferences;
  final ControlErrorCode? failure;
}
