import 'dart:io';
import 'dart:math';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/volume_state.dart';
import 'volume_service.dart';

/// Controls the default output through `pactl`, which speaks to both PipeWire
/// and PulseAudio.
class LinuxVolumeService implements VolumeService {
  const LinuxVolumeService();

  static const String _executable = 'pactl';
  static const String _defaultSink = '@DEFAULT_SINK@';
  static const Map<String, String> _untranslatedOutput = {'LC_ALL': 'C'};
  static final RegExp _percentagePattern = RegExp(r'(\d+)%');
  static final RegExp _mutedPattern = RegExp(r'Mute:\s*yes');

  @override
  Future<VolumeState> readVolume() async {
    final volumeOutput = await _run(['get-sink-volume', _defaultSink]);
    final muteOutput = await _run(['get-sink-mute', _defaultSink]);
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
      _run(['set-sink-volume', _defaultSink, '$level%']);

  @override
  Future<void> setMuted({required bool isMuted}) =>
      _run(['set-sink-mute', _defaultSink, isMuted ? '1' : '0']);

  Future<String> _run(List<String> arguments) async {
    final ProcessResult processResult;
    try {
      processResult = await Process.run(
        _executable,
        arguments,
        environment: _untranslatedOutput,
      );
    } on ProcessException {
      throw const ControlException(
        ControlErrorCode.volumeUnavailable,
        'pactl could not be started',
      );
    }
    if (processResult.exitCode != 0) {
      throw ControlException(
        ControlErrorCode.volumeUnavailable,
        'pactl ${arguments.first} exited with ${processResult.exitCode}',
      );
    }
    return processResult.stdout as String;
  }
}
