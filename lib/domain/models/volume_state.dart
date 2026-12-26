class VolumeState {
  VolumeState({required this.level, required this.isMuted}) {
    RangeError.checkValueInInterval(level, minLevel, maxLevel, 'level');
  }

  static const int minLevel = 0;
  static const int maxLevel = 100;

  final int level;
  final bool isMuted;

  @override
  bool operator ==(Object other) =>
      other is VolumeState && other.level == level && other.isMuted == isMuted;

  @override
  int get hashCode => Object.hash(level, isMuted);
}
