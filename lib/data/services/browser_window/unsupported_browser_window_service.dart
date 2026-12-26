import '../../../domain/models/control_exception.dart';
import 'browser_window_service.dart';

/// Used on Wayland, whose compositors do not let a program see the windows of
/// the others.
class UnsupportedBrowserWindowService implements BrowserWindowService {
  const UnsupportedBrowserWindowService();

  @override
  Future<void> focus({RegExp? pageTitle}) async => throw const ControlException(
    ControlErrorCode.browserUnavailable,
    'Finding the browser is not supported on this desktop session',
  );
}
