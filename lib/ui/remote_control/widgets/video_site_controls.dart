import 'package:material_ui/material_ui.dart';

import '../../../domain/models/video_site.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';
import '../../core/labeled_icon_button.dart';
import 'playback_card.dart';

extension VideoSiteLabels on VideoSite {
  String labelIn(AppLocalizations localizations) => switch (this) {
    VideoSite.youtube => localizations.youtube,
    VideoSite.netflix => localizations.netflix,
  };
}

class VideoSiteControls extends StatelessWidget {
  const VideoSiteControls({
    required this.site,
    required this.onAction,
    required this.onOpened,
    super.key,
  });

  final VideoSite site;
  final ValueChanged<VideoAction> onAction;
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.small,
      children: [
        PlaybackRow(
          previousIcon: Icons.replay_10,
          previousLabel: localizations.rewind,
          onPrevious: () => onAction(VideoAction.rewind),
          onPlayPause: () => onAction(VideoAction.playPause),
          nextIcon: Icons.forward_10,
          nextLabel: localizations.fastForward,
          onNext: () => onAction(VideoAction.forward),
        ),
        for (final actions in _rows)
          Row(
            spacing: AppSpacing.small,
            children: [
              for (final action in actions)
                Expanded(
                  child: LabeledIconButton(
                    icon: _iconOf(action),
                    label: _labelOf(action, localizations),
                    onPressed: () => onAction(action),
                  ),
                ),
            ],
          ),
        TextButton.icon(
          onPressed: onOpened,
          icon: const Icon(Icons.open_in_new),
          label: Text(localizations.openSite(site.labelIn(localizations))),
        ),
      ],
    );
  }

  List<List<VideoAction>> get _rows => switch (site) {
    VideoSite.youtube => const [
      [VideoAction.previous, VideoAction.toggleCaptions, VideoAction.next],
      [VideoAction.slower, VideoAction.toggleFullScreen, VideoAction.faster],
    ],
    VideoSite.netflix => const [
      [VideoAction.skipIntro, VideoAction.toggleFullScreen],
    ],
  };

  IconData _iconOf(VideoAction action) => switch (action) {
    VideoAction.playPause => Icons.play_arrow,
    VideoAction.rewind => Icons.replay_10,
    VideoAction.forward => Icons.forward_10,
    VideoAction.previous => Icons.skip_previous,
    VideoAction.next => Icons.skip_next,
    VideoAction.skipIntro => Icons.fast_forward,
    VideoAction.toggleCaptions => Icons.closed_caption_outlined,
    VideoAction.toggleFullScreen => Icons.fullscreen,
    VideoAction.slower => Icons.remove,
    VideoAction.faster => Icons.add,
  };

  String _labelOf(VideoAction action, AppLocalizations localizations) =>
      switch (action) {
        VideoAction.playPause => localizations.playPause,
        VideoAction.rewind => localizations.rewind,
        VideoAction.forward => localizations.fastForward,
        VideoAction.previous => localizations.previousTrack,
        VideoAction.next => localizations.nextTrack,
        VideoAction.skipIntro => localizations.skipIntro,
        VideoAction.toggleCaptions => localizations.captions,
        VideoAction.toggleFullScreen => localizations.fullScreen,
        VideoAction.slower => localizations.slower,
        VideoAction.faster => localizations.faster,
      };
}
