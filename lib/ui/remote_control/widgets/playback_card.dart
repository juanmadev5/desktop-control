import 'package:material_ui/material_ui.dart';

import '../../../domain/models/keyboard_key.dart';
import '../../../domain/models/video_site.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';
import '../../core/section_card.dart';
import 'video_site_controls.dart';

/// Controls whatever is playing, or a video site through its own shortcuts.
class PlaybackCard extends StatefulWidget {
  const PlaybackCard({
    required this.onMediaKeyPressed,
    required this.onVideoAction,
    required this.onSiteOpened,
    super.key,
  });

  final ValueChanged<KeyboardKey> onMediaKeyPressed;
  final void Function(VideoSite site, VideoAction action) onVideoAction;
  final ValueChanged<VideoSite> onSiteOpened;

  @override
  State<PlaybackCard> createState() => _PlaybackCardState();
}

class _PlaybackCardState extends State<PlaybackCard> {
  /// Null for the media keys, which work with any player.
  VideoSite? _selectedSite;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      children: [
        SegmentedButton<VideoSite?>(
          showSelectedIcon: false,
          segments: [
            for (final site in [null, ...VideoSite.values])
              ButtonSegment(
                value: site,
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    site?.labelIn(localizations) ?? localizations.anyPlayer,
                  ),
                ),
              ),
          ],
          selected: {_selectedSite},
          onSelectionChanged: (selection) =>
              setState(() => _selectedSite = selection.single),
        ),
        if (_selectedSite case final site?)
          VideoSiteControls(
            site: site,
            onAction: (action) => widget.onVideoAction(site, action),
            onOpened: () => widget.onSiteOpened(site),
          )
        else
          PlaybackRow(
            previousIcon: Icons.skip_previous,
            previousLabel: localizations.previousTrack,
            onPrevious: () =>
                widget.onMediaKeyPressed(KeyboardKey.mediaPrevious),
            onPlayPause: () =>
                widget.onMediaKeyPressed(KeyboardKey.mediaPlayPause),
            nextIcon: Icons.skip_next,
            nextLabel: localizations.nextTrack,
            onNext: () => widget.onMediaKeyPressed(KeyboardKey.mediaNext),
          ),
      ],
    );
  }
}

/// The play button between the two that move through what is playing.
class PlaybackRow extends StatelessWidget {
  const PlaybackRow({
    required this.previousIcon,
    required this.previousLabel,
    required this.onPrevious,
    required this.onPlayPause,
    required this.nextIcon,
    required this.nextLabel,
    required this.onNext,
    super.key,
  });

  final IconData previousIcon;
  final String previousLabel;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final IconData nextIcon;
  final String nextLabel;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton.filledTonal(
          tooltip: previousLabel,
          iconSize: AppSizes.playbackIcon,
          icon: Icon(previousIcon),
          onPressed: onPrevious,
        ),
        IconButton.filled(
          tooltip: AppLocalizations.of(context).playPause,
          iconSize: AppSizes.playbackIcon,
          // The computer does not tell whether something is playing.
          icon: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(Icons.play_arrow), Icon(Icons.pause)],
          ),
          onPressed: onPlayPause,
        ),
        IconButton.filledTonal(
          tooltip: nextLabel,
          iconSize: AppSizes.playbackIcon,
          icon: Icon(nextIcon),
          onPressed: onNext,
        ),
      ],
    ),
  );
}
