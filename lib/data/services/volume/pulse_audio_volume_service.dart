import 'dart:math';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/volume_state.dart';
import 'volume_command.dart';
import 'volume_service.dart';

/// Controls the default output through `pactl`, which speaks to PulseAudio
/// and to the systems that replace it.
class PulseAudioVolumeService implements VolumeService {
  const PulseAudioVolumeService();

  static const VolumeCommand _command = VolumeCommand('pactl');
  static const String _defaultSink = '@DEFAULT_SINK@';
  static final RegExp _percentagePattern = RegExp(r'(\d+)%');
  static final RegExp _mutedPattern = RegExp(r'Mute:\s*yes');

  @override
  Future<VolumeState> readVolume() async {
    final volumeOutput = await _command.run(['get-sink-volume', _defaultSink]);
    final muteOutput = await _command.run(['get-sink-mute', _defaultSink]);
    final percentage = _percentagePattern.firstMatch(volumeOutput)?.group(1);
    if (percentage == null) {
      throw const ControlException(
        ControlErrorCode.volumeUnavailable,
        'pactl returned no volume percentage',
      );
    }
    return VolumeState(
      level: min(int.parse(percentage), VolumeState.maxLevel),
      isMuted: _mutedPattern.hasMatch(muteOutput),
    );
  }

  @override
  Future<void> setLevel(int level) =>
      _command.run(['set-sink-volume', _defaultSink, '$level%']);

  @override
  Future<void> setMuted({required bool isMuted}) =>
      _command.run(['set-sink-mute', _defaultSink, isMuted ? '1' : '0']);
}
