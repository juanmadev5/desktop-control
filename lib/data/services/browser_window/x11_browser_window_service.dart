import '../../../domain/models/control_exception.dart';
import '../x11/window_manager_client.dart';
import 'browser_window_service.dart';

class X11BrowserWindowService implements BrowserWindowService {
  const X11BrowserWindowService();

  /// Beginnings of the window class, which also covers the beta, ESR, Snap and
  /// Flatpak editions.
  static const List<String> _browserClassPrefixes = [
    'google-chrome',
    'com.google.chrome',
    'chromium',
    'org.chromium.',
    'microsoft-edge',
    'com.microsoft.edge',
    'brave',
    'com.brave.',
    'opera',
    'com.opera.',
    'vivaldi',
    'com.vivaldi.',
    'firefox',
    'org.mozilla.firefox',
    'librewolf',
    'io.gitlab.librewolf',
    'waterfox',
  ];

  /// Web applications in their own window have neither tabs nor address bar.
  static const String _webApplicationPrefix = 'crx_';
  static const ControlException _noBrowser = ControlException(
    ControlErrorCode.browserUnavailable,
    'No browser window is open',
  );
  static const ControlException _noMatchingPage = ControlException(
    ControlErrorCode.videoSiteUnavailable,
    'No browser window shows the page',
  );
  static const Duration _pollInterval = Duration(milliseconds: 20);
  static const Duration _focusTimeout = Duration(seconds: 1);

  // The window manager announces the change slightly before it is complete.
  static const Duration _settleDelay = Duration(milliseconds: 100);

  @override
  Future<void> focus({RegExp? pageTitle}) async {
    final windowManager = WindowManagerClient.open(
      ControlErrorCode.browserUnavailable,
    );
    try {
      final activeWindow = windowManager.readActiveWindow();
      final isAlreadyActive =
          activeWindow != null &&
          _isTarget(windowManager, activeWindow, pageTitle);
      if (isAlreadyActive) return;
      final browser = _findBrowser(windowManager, pageTitle);
      windowManager.requestActivation(browser);
      await _waitUntilActive(windowManager, browser);
    } finally {
      windowManager.close();
    }
  }

  int _findBrowser(WindowManagerClient windowManager, RegExp? pageTitle) {
    final browsers = windowManager
        .readWindows()
        .where((window) => _isTarget(windowManager, window, pageTitle))
        .toList();
    if (browsers.isEmpty) {
      throw pageTitle == null ? _noBrowser : _noMatchingPage;
    }
    // Floating videos are browser windows too, always kept above the rest.
    return browsers.firstWhere(
      (window) => !windowManager.isKeptAbove(window),
      orElse: () => browsers.first,
    );
  }

  bool _isTarget(
    WindowManagerClient windowManager,
    int window,
    RegExp? pageTitle,
  ) {
    final classNames = windowManager
        .readClassNames(window)
        .map((name) => name.toLowerCase())
        .toList();
    if (classNames.isEmpty) return false;
    final isWebApplication = classNames.first.startsWith(_webApplicationPrefix);
    if (isWebApplication && pageTitle == null) return false;
    final isBrowser = _browserClassPrefixes.any(classNames.last.startsWith);
    if (!isBrowser && !isWebApplication) return false;
    return pageTitle?.hasMatch(windowManager.readTitle(window)) ?? true;
  }

  Future<void> _waitUntilActive(
    WindowManagerClient windowManager,
    int window,
  ) async {
    final stopwatch = Stopwatch()..start();
    while (windowManager.readActiveWindow() != window) {
      if (stopwatch.elapsed > _focusTimeout) {
        throw const ControlException(
          ControlErrorCode.browserUnavailable,
          'The window manager did not bring the browser to the front',
        );
      }
      await Future<void>.delayed(_pollInterval);
    }
    await Future<void>.delayed(_settleDelay);
  }
}
