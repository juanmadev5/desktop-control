abstract interface class BrowserWindowService {
  /// Brings the browser used last to the front. Completes once it receives the
  /// keyboard, and fails otherwise, so that no other program gets its keys.
  ///
  /// With a [pageTitle], only the windows whose visible page matches it count,
  /// web applications included.
  Future<void> focus({RegExp? pageTitle});
}
