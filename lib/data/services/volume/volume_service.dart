import '../../../domain/models/volume_state.dart';

abstract interface class VolumeService {
  Future<VolumeState> readVolume();

  Future<void> setLevel(int level);

  Future<void> setMuted({required bool isMuted});
}
