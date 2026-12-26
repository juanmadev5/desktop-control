import 'package:desktop_control/data/models/video_shortcuts.dart';
import 'package:desktop_control/domain/models/video_site.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final site in VideoSite.values) {
    for (final action in site.actions) {
      test('given ${site.name} when doing ${action.name} then it has a '
          'shortcut', () {
        // When
        void act() => VideoShortcuts.of(site, action);

        // Then
        expect(act, returnsNormally);
      });
    }
  }

  const siteByTitle = <String, VideoSite?>{
    'A video - YouTube - Google Chrome': VideoSite.youtube,
    '(3) A video - YouTube - Brave': VideoSite.youtube,
    'A video - YouTube — Mozilla Firefox': VideoSite.youtube,
    'A video - YouTube y 2 páginas más - Personal: Microsoft Edge':
        VideoSite.youtube,
    'YouTube - Google Chrome': VideoSite.youtube,
    '(3) YouTube': VideoSite.youtube,
    'Trailer - Netflix - YouTube - Google Chrome': VideoSite.youtube,
    'Netflix - Google Chrome': VideoSite.netflix,
    'Inicio - Netflix — Mozilla Firefox': VideoSite.netflix,
    'A song - YouTube Music - Google Chrome': null,
    'Channel content - YouTube Studio - Google Chrome': null,
    'How YouTube works - Wikipedia - Google Chrome': null,
    'Inbox - Google Chrome': null,
  };
  siteByTitle.forEach((title, expectedSite) {
    test(
      'given "$title" when matching it then it is ${expectedSite?.name}',
      () {
        // When
        final matches = VideoSite.values.where(
          (site) => VideoShortcuts.titlePatternOf(site).hasMatch(title),
        );

        // Then
        expect(matches, [?expectedSite]);
      },
    );
  });
}
