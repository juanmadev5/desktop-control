import '../../domain/models/control_exception.dart';
import '../../domain/models/volume_state.dart';
import 'control_api.dart';

class CommandReply {
  const CommandReply({required this.requestId, this.volume, this.error});

  final int requestId;
  final VolumeState? volume;
  final ControlErrorCode? error;

  Map<String, Object?> toJson() => {
    ControlApi.requestIdKey: requestId,
    if (volume case final volume?)
      ControlApi.volumeKey: {
        ControlApi.levelKey: volume.level,
        ControlApi.mutedKey: volume.isMuted,
      },
    if (error case final error?) ControlApi.errorKey: error.name,
  };

  static CommandReply? tryParse(Object? payload) {
    if (payload is! Map<String, Object?>) return null;
    final requestId = payload[ControlApi.requestIdKey];
    if (requestId is! int) return null;
    final errorName = payload[ControlApi.errorKey];
    if (errorName != null) {
      return CommandReply(
        requestId: requestId,
        error:
            ControlErrorCode.values.asNameMap()[errorName] ??
            ControlErrorCode.unexpected,
      );
    }
    return CommandReply(
      requestId: requestId,
      volume: _parseVolume(payload[ControlApi.volumeKey]),
    );
  }

  static VolumeState? _parseVolume(Object? payload) {
    if (payload is! Map<String, Object?>) return null;
    final level = payload[ControlApi.levelKey];
    final isMuted = payload[ControlApi.mutedKey];
    if (level is! int || isMuted is! bool) return null;
    if (level < VolumeState.minLevel || level > VolumeState.maxLevel) {
      return null;
    }
    return VolumeState(level: level, isMuted: isMuted);
  }
}
