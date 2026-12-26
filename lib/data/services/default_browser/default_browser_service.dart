abstract interface class DefaultBrowserService {
  /// Opens [page] in the browser chosen in the system settings, starting it if
  /// needed.
  Future<void> open(Uri page);
}
