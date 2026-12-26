import '../../domain/models/paired_device.dart';

class StoredDevice {
  const StoredDevice({required this.device, required this.tokenHash});

  factory StoredDevice.fromJson(Map<String, Object?> fields) => StoredDevice(
    device: PairedDevice(
      id: fields[_idKey]! as String,
      name: fields[_nameKey]! as String,
      pairedAt: DateTime.parse(fields[_pairedAtKey]! as String),
    ),
    tokenHash: fields[_tokenHashKey]! as String,
  );

  static const String _idKey = 'id';
  static const String _nameKey = 'name';
  static const String _pairedAtKey = 'pairedAt';
  static const String _tokenHashKey = 'tokenHash';

  final PairedDevice device;
  final String tokenHash;

  Map<String, Object?> toJson() => {
    _idKey: device.id,
    _nameKey: device.name,
    _pairedAtKey: device.pairedAt.toUtc().toIso8601String(),
    _tokenHashKey: tokenHash,
  };
}
