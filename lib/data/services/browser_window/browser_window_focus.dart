import '../../../domain/models/control_exception.dart';

/// What looking for a browser and focusing it have in common on every system.
abstract final class BrowserWindowFocus {
  static const Duration _pollInterval = Duration(milliseconds: 20);
  static const Duration _timeout = Duration(seconds: 1);

  // The system announces the change slightly before it is complete.
  static const Duration _settleDelay = Duration(milliseconds: 100);

  static const ControlException _noBrowser = ControlException(
    ControlErrorCode.browserUnavailable,
    'No browser window is open',
  );
  static const ControlException _noMatchingPage = ControlException(
    ControlErrorCode.videoSiteUnavailable,
    'No browser window shows the page',
  );

  /// The failure of a search for any browser, or for one showing [pageTitle].
  static ControlException notFound(RegExp? pageTitle) {
    if (pageTitle == null) return _noBrowser;
    return _noMatchingPage;
  }

  /// Throws a [ControlException] with [failureMessage] when the window does not
  /// become active in time.
  static Future<void> waitUntilActive(
    bool Function() isActive, {
    required String failureMessage,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (!isActive()) {
      if (stopwatch.elapsed > _timeout) {
        throw ControlException(
          ControlErrorCode.browserUnavailable,
          failureMessage,
        );
      }
      await Future<void>.delayed(_pollInterval);
    }
    await Future<void>.delayed(_settleDelay);
  }
}
