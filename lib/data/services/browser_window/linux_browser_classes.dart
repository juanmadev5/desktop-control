abstract final class LinuxBrowserClasses {
  /// Beginnings of the window class, which also covers the beta, ESR, Snap and
  /// Flatpak editions.
  static const List<String> prefixes = [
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
}
