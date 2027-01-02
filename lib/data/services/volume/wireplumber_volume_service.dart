import 'dart:math';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/volume_state.dart';
import 'volume_command.dart';
import 'volume_service.dart';

/// Controls the default output through `wpctl`, which comes with WirePlumber,
/// the session manager of PipeWire.
class WirePlumberVolumeService implements VolumeService {
  const WirePlumberVolumeService([
    this._command = const VolumeCommand(executable),
  ]);

  static const String executable = 'wpctl';
  static const String _defaultSink = '@DEFAULT_AUDIO_SINK@';
  static const String _mutedMark = '[MUTED]';
  static final RegExp _levelPattern = RegExp(r'Volume:\s*(\d+(?:\.\d+)?)');

  final VolumeCommand _command;

  @override
  Future<VolumeState> readVolume() async {
    final output = await _command.run(['get-volume', _defaultSink]);
    final fraction = _levelPattern.firstMatch(output)?.group(1);
    if (fraction == null) {
      throw const ControlException(
        ControlErrorCode.volumeUnavailable,
        'wpctl returned no volume',
      );
    }
    final level = (double.parse(fraction) * VolumeState.maxLevel).round();
    return VolumeState(
      level: min(level, VolumeState.maxLevel),
      isMuted: output.contains(_mutedMark),
    );
  }

  @override
  Future<void> setLevel(int level) =>
      _command.run(['set-volume', _defaultSink, '$level%']);

  @override
  Future<void> setMuted({required bool isMuted}) =>
      _command.run(['set-mute', _defaultSink, isMuted ? '1' : '0']);
}
