import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import 'browser_window_service.dart';

class WindowsBrowserWindowService implements BrowserWindowService {
  const WindowsBrowserWindowService();

  static const Set<String> _browserExecutables = {
    'chrome.exe',
    'chromium.exe',
    'msedge.exe',
    'brave.exe',
    'opera.exe',
    'vivaldi.exe',
    'firefox.exe',
    'librewolf.exe',
    'waterfox.exe',
  };

  /// Classes of the main windows, unlike those of menus and helper windows.
  static const Set<String> _browserWindowClasses = {
    'Chrome_WidgetWin_1',
    'MozillaWindowClass',
  };
  static const int _maxClassLength = 256;
  static const int _maxTitleLength = 1024;
  static const int _maxPathLength = 32768;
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
  static const Duration _settleDelay = Duration(milliseconds: 100);

  @override
  Future<void> focus({RegExp? pageTitle}) async {
    if (_isTarget(GetForegroundWindow(), pageTitle)) return;
    final browser = _findBrowser(pageTitle);
    if (IsIconic(browser)) ShowWindow(browser, SW_RESTORE);
    _bringToFront(browser);
    await _waitUntilActive(browser);
  }

  /// Walks the windows from the front to the back.
  HWND _findBrowser(RegExp? pageTitle) {
    var window = GetTopWindow(null).value;
    while (window.address != 0) {
      if (_isTarget(window, pageTitle)) return window;
      window = GetWindow(window, GW_HWNDNEXT).value;
    }
    throw pageTitle == null ? _noBrowser : _noMatchingPage;
  }

  bool _isTarget(HWND window, RegExp? pageTitle) {
    if (window.address == 0 || !IsWindowVisible(window)) return false;
    final title = _readTitle(window);
    if (title.isEmpty) return false;
    if (pageTitle != null && !pageTitle.hasMatch(title)) return false;
    return _browserWindowClasses.contains(_readClassName(window)) &&
        _browserExecutables.contains(_readExecutableName(window));
  }

  String _readTitle(HWND window) => using((arena) {
    final buffer = arena<Uint16>(_maxTitleLength).cast<Utf16>();
    final length = GetWindowText(window, PWSTR(buffer), _maxTitleLength).value;
    return buffer.toDartString(length: length);
  });

  String _readClassName(HWND window) => using((arena) {
    final buffer = arena<Uint16>(_maxClassLength).cast<Utf16>();
    final length = GetClassName(window, PWSTR(buffer), _maxClassLength).value;
    return buffer.toDartString(length: length);
  });

  String? _readExecutableName(HWND window) => using((arena) {
    final processId = arena<Uint32>();
    GetWindowThreadProcessId(window, processId);
    final process = OpenProcess(
      PROCESS_QUERY_LIMITED_INFORMATION,
      false,
      processId.value,
    ).value;
    if (process.address == 0) return null;
    try {
      final path = arena<Uint16>(_maxPathLength).cast<Utf16>();
      final length = arena<Uint32>()..value = _maxPathLength;
      final isRead = QueryFullProcessImageName(
        process,
        PROCESS_NAME_WIN32,
        PWSTR(path),
        length,
      ).value;
      if (!isRead) return null;
      return path
          .toDartString(length: length.value)
          .split(r'\')
          .last
          .toLowerCase();
    } finally {
      CloseHandle(process);
    }
  });

  /// Windows only lets a background program change the active window while Alt
  /// is held.
  void _bringToFront(HWND window) {
    _sendAlt(KEYBD_EVENT_FLAGS(0));
    SetForegroundWindow(window);
    _sendAlt(KEYEVENTF_KEYUP);
  }

  void _sendAlt(KEYBD_EVENT_FLAGS flags) => using((arena) {
    final input = arena<INPUT>();
    input.ref
      ..type = INPUT_KEYBOARD
      ..ki.wVk = VK_MENU
      ..ki.dwFlags = flags;
    SendInput(1, input, sizeOf<INPUT>());
  });

  Future<void> _waitUntilActive(HWND window) async {
    final stopwatch = Stopwatch()..start();
    while (GetForegroundWindow().address != window.address) {
      if (stopwatch.elapsed > _focusTimeout) {
        throw const ControlException(
          ControlErrorCode.browserUnavailable,
          'Windows did not bring the browser to the front',
        );
      }
      await Future<void>.delayed(_pollInterval);
    }
    await Future<void>.delayed(_settleDelay);
  }
}
