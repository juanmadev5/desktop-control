import 'package:desktop_control/data/services/browser_window/gnome_browser_window_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final anyBrowser = GnomeBrowserWindowService.browserPattern;
  final browserOrApplication =
      GnomeBrowserWindowService.browserOrWebApplicationPattern;

  for (final windowClass in [
    'google-chrome',
    'brave-origin',
    'brave-browser',
    'firefox_firefox',
    'org.mozilla.firefox',
    'chromium',
    'microsoft-edge',
  ]) {
    test('given the browser $windowClass when matching then it is '
        'found', () {
      expect(anyBrowser.hasMatch(windowClass), isTrue);
      expect(browserOrApplication.hasMatch(windowClass), isTrue);
    });
  }

  for (final windowClass in [
    'chrome-agimnkijcaahngcdmfeangaknmldooml-default',
    'brave-agimnkijcaahngcdmfeangaknmldooml-profile_1',
    'crx_agimnkijcaahngcdmfeangaknmldooml',
  ]) {
    test('given the web application $windowClass when matching then it only '
        'counts for its page', () {
      expect(anyBrowser.hasMatch(windowClass), isFalse);
      expect(browserOrApplication.hasMatch(windowClass), isTrue);
    });
  }

  for (final windowClass in ['code', 'org.gnome.texteditor', 'my-firefox']) {
    test('given the program $windowClass when matching then it is never '
        'found', () {
      expect(anyBrowser.hasMatch(windowClass), isFalse);
      expect(browserOrApplication.hasMatch(windowClass), isFalse);
    });
  }
}
