class PairedDevice {
  const PairedDevice({
    required this.id,
    required this.name,
    required this.pairedAt,
  });

  static const int maxNameLength = 64;

  final String id;
  final String name;
  final DateTime pairedAt;
}
