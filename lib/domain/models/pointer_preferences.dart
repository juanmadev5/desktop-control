/// How finger movements turn into pointer movements, as percentages of the
/// default behavior.
class PointerPreferences {
  PointerPreferences({
    this.sensitivity = defaultPercentage,
    this.acceleration = defaultPercentage,
  }) {
    RangeError.checkValueInInterval(
      sensitivity,
      minSensitivity,
      maxPercentage,
      'sensitivity',
    );
    RangeError.checkValueInInterval(
      acceleration,
      minAcceleration,
      maxPercentage,
      'acceleration',
    );
  }

  static const int defaultPercentage = 100;
  static const int minSensitivity = 20;

  /// Without acceleration the pointer always covers the same distance.
  static const int minAcceleration = 0;
  static const int maxPercentage = 300;

  final int sensitivity;
  final int acceleration;

  PointerPreferences copyWith({int? sensitivity, int? acceleration}) =>
      PointerPreferences(
        sensitivity: sensitivity ?? this.sensitivity,
        acceleration: acceleration ?? this.acceleration,
      );

  @override
  bool operator ==(Object other) =>
      other is PointerPreferences &&
      other.sensitivity == sensitivity &&
      other.acceleration == acceleration;

  @override
  int get hashCode => Object.hash(sensitivity, acceleration);
}
