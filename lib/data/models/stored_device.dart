import '../../domain/models/paired_device.dart';

class StoredDevice {
  const StoredDevice({required this.device, required this.tokenHash});

  static const String _idKey = 'id';
  static const String _nameKey = 'name';
  static const String _pairedAtKey = 'pairedAt';
  static const String _tokenHashKey = 'tokenHash';

  final PairedDevice device;
  final String tokenHash;

  static StoredDevice? tryParse(Object? entry) {
    if (entry case {
      _idKey: final String id,
      _nameKey: final String name,
      _pairedAtKey: final String pairedAtText,
      _tokenHashKey: final String tokenHash,
    }) {
      final pairedAt = DateTime.tryParse(pairedAtText);
      if (pairedAt == null) return null;
      return StoredDevice(
        device: PairedDevice(id: id, name: name, pairedAt: pairedAt),
        tokenHash: tokenHash,
      );
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    _idKey: device.id,
    _nameKey: device.name,
    _pairedAtKey: device.pairedAt.toUtc().toIso8601String(),
    _tokenHashKey: tokenHash,
  };
}
