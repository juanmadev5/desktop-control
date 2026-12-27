import '../../domain/models/control_exception.dart';
import '../../domain/models/keyboard_key.dart';
import '../../domain/models/video_site.dart';
import 'browser_shortcuts.dart';

abstract final class VideoShortcuts {
  static const Map<VideoAction, KeyCombination> _youtube = {
    VideoAction.playPause: (modifiers: {}, key: KeyboardKey.k),
    VideoAction.rewind: (modifiers: {}, key: KeyboardKey.j),
    VideoAction.forward: (modifiers: {}, key: KeyboardKey.l),
    VideoAction.previous: (modifiers: {KeyModifier.shift}, key: KeyboardKey.p),
    VideoAction.next: (modifiers: {KeyModifier.shift}, key: KeyboardKey.n),
    VideoAction.toggleCaptions: (modifiers: {}, key: KeyboardKey.c),
    VideoAction.toggleFullScreen: (modifiers: {}, key: KeyboardKey.f),
    // Documented as "<" and ">", but YouTube looks at the key and not at the
    // character, which is on other keys in most layouts.
    VideoAction.slower: (
      modifiers: {KeyModifier.shift},
      key: KeyboardKey.comma,
    ),
    VideoAction.faster: (
      modifiers: {KeyModifier.shift},
      key: KeyboardKey.period,
    ),
  };

  static const Map<VideoAction, KeyCombination> _netflix = {
    VideoAction.playPause: (modifiers: {}, key: KeyboardKey.space),
    VideoAction.rewind: (modifiers: {}, key: KeyboardKey.arrowLeft),
    VideoAction.forward: (modifiers: {}, key: KeyboardKey.arrowRight),
    VideoAction.skipIntro: (modifiers: {}, key: KeyboardKey.s),
    VideoAction.toggleFullScreen: (modifiers: {}, key: KeyboardKey.f),
  };

  static KeyCombination of(VideoSite site, VideoAction action) =>
      switch (site) {
        VideoSite.youtube => _youtube,
        VideoSite.netflix => _netflix,
      }[action] ??
      (throw ControlException(
        ControlErrorCode.invalidCommand,
        '${site.name} has no shortcut for ${action.name}',
      ));

  /// Matches the title of the windows that show [site], such as
  /// "(3) A video - YouTube - Google Chrome".
  static RegExp titlePatternOf(VideoSite site) {
    final siteName = switch (site) {
      VideoSite.youtube => 'YouTube',
      VideoSite.netflix => 'Netflix',
    };
    // Sister sites have other shortcuts, and a video on YouTube may have the
    // name of the other site at the end of its title.
    return RegExp(
      '(?:^|[-–—)] )$siteName'
      r'(?! (?:Music|Studio|Kids|TV)\b| - YouTube\b)(?: |$)',
    );
  }
}
