import '../../../domain/models/control_exception.dart';
import 'text_input_service.dart';

/// Used on Wayland, whose compositors do not let X11 clients type into other
/// applications.
class UnsupportedTextInputService implements TextInputService {
  const UnsupportedTextInputService();

  @override
  Future<void> typeText(String text) async => throw const ControlException(
    ControlErrorCode.textInputUnavailable,
    'Text input is not supported on this desktop session',
  );
}
