import 'package:material_ui/material_ui.dart';

import '../../../domain/models/volume_state.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/section_card.dart';

class VolumeCard extends StatelessWidget {
  const VolumeCard({
    required this.volume,
    required this.onLevelChanged,
    required this.onLevelStepped,
    required this.onMutedChanged,
    super.key,
  });

  final VolumeState? volume;
  final ValueChanged<int> onLevelChanged;

  /// Receives how much to raise the level, negative to lower it.
  final ValueChanged<int> onLevelStepped;
  final ValueChanged<bool> onMutedChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final currentVolume = volume;
    return SectionCard(
      title: localizations.volume,
      children: [
        if (currentVolume == null)
          Text(localizations.errorVolumeUnavailable)
        else
          _VolumeControls(
            volume: currentVolume,
            onLevelChanged: onLevelChanged,
            onLevelStepped: onLevelStepped,
            onMutedChanged: onMutedChanged,
          ),
      ],
    );
  }
}

class _VolumeControls extends StatefulWidget {
  const _VolumeControls({
    required this.volume,
    required this.onLevelChanged,
    required this.onLevelStepped,
    required this.onMutedChanged,
  });

  final VolumeState volume;
  final ValueChanged<int> onLevelChanged;
  final ValueChanged<int> onLevelStepped;
  final ValueChanged<bool> onMutedChanged;

  @override
  State<_VolumeControls> createState() => _VolumeControlsState();
}

class _VolumeControlsState extends State<_VolumeControls> {
  static const int _step = 2;

  /// Where the finger is, so that the slider follows it between two levels and
  /// whatever the computer answers. Null while nobody drags it.
  double? _draggedLevel;

  void _drag(double position) {
    final previousLevel = _level;
    setState(() => _draggedLevel = position);
    if (_level != previousLevel) widget.onLevelChanged(_level);
  }

  /// Null when the level is already at the limit in the direction of [delta].
  VoidCallback? _stepperOf(int delta) {
    final nextLevel = (_level + delta).clamp(
      VolumeState.minLevel,
      VolumeState.maxLevel,
    );
    if (nextLevel == _level) return null;
    return () => widget.onLevelStepped(delta);
  }

  int get _level => _draggedLevel?.round() ?? widget.volume.level;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isMuted = widget.volume.isMuted;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: isMuted ? localizations.unmute : localizations.mute,
              icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
              onPressed: () => widget.onMutedChanged(!isMuted),
            ),
            Expanded(
              child: Slider(
                max: VolumeState.maxLevel.toDouble(),
                value: _draggedLevel ?? widget.volume.level.toDouble(),
                semanticFormatterCallback: (position) =>
                    localizations.volumeLevel(position.round()),
                onChanged: _drag,
                onChangeEnd: (_) => setState(() => _draggedLevel = null),
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton.filledTonal(
              tooltip: localizations.volumeDown,
              icon: const Icon(Icons.remove),
              onPressed: _stepperOf(-_step),
            ),
            Text(
              localizations.volumeLevel(_level),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton.filledTonal(
              tooltip: localizations.volumeUp,
              icon: const Icon(Icons.add),
              onPressed: _stepperOf(_step),
            ),
          ],
        ),
      ],
    );
  }
}
