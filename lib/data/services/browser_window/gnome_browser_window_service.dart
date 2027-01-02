import 'package:dbus/dbus.dart';

import '../../../domain/models/control_exception.dart';
import 'browser_window_focus.dart';
import 'browser_window_service.dart';
import 'linux_browser_classes.dart';

/// Asks the GNOME Shell extension in `linux/gnome-extension/`, because Wayland
/// does not let a program see or focus the windows of the others.
class GnomeBrowserWindowService implements BrowserWindowService {
  const GnomeBrowserWindowService(this._bus);

  static const String _shellName = 'org.gnome.Shell';
  static const String _objectPath = '/com/jmdev/app/DesktopControl';
  static const String _interface = 'com.jmdev.app.DesktopControl.Windows';
  static const String _activeResult = 'active';
  static const String _notFoundResult = 'not-found';
  static const String _anyTitle = '';

  /// Chromium names the windows of the web applications after the browser, the
  /// application and the profile. They have neither tabs nor address bar.
  static const String _webApplication =
      r'(?:chrome|chromium|msedge|brave|opera|vivaldi)-.+-(?:default|profile_.+)$';

  /// The class of a window as the extension compares it, in lower case.
  static final RegExp browserPattern = RegExp(
    '^(?!$_webApplication|crx_)(?:$_browserPrefixes)',
  );
  static final RegExp browserOrWebApplicationPattern = RegExp(
    '^(?:$_webApplication|crx_|$_browserPrefixes)',
  );

  static final String _browserPrefixes = LinuxBrowserClasses.prefixes
      .map(RegExp.escape)
      .join('|');

  final DBusClient _bus;

  @override
  Future<void> focus({RegExp? pageTitle}) async {
    final windowClass = pageTitle == null
        ? browserPattern
        : browserOrWebApplicationPattern;
    final result = await _activate(windowClass, pageTitle);
    if (result == _activeResult) return;
    if (result == _notFoundResult) throw BrowserWindowFocus.notFound(pageTitle);
    throw const ControlException(
      ControlErrorCode.browserUnavailable,
      'GNOME did not bring the browser to the front',
    );
  }

  Future<String> _activate(RegExp windowClass, RegExp? pageTitle) async {
    try {
      final response = await _bus.callMethod(
        destination: _shellName,
        path: DBusObjectPath(_objectPath),
        interface: _interface,
        name: 'Activate',
        values: [
          DBusString(windowClass.pattern),
          DBusString(pageTitle?.pattern ?? _anyTitle),
        ],
        replySignature: DBusSignature('s'),
      );
      return response.values.single.asString();
    } on DBusMethodResponseException catch (exception) {
      throw ControlException(
        ControlErrorCode.browserUnavailable,
        'The GNOME extension is not enabled: $exception',
      );
    }
  }
}
