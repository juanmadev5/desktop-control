import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../core/secure_random.dart';
import '../../domain/models/device_credential.dart';
import '../../domain/models/paired_device.dart';
import '../models/stored_content.dart';
import '../models/stored_device.dart';
import '../services/secure_storage/secure_storage_service.dart';

abstract interface class PairedDeviceRepository {
  List<PairedDevice> get devices;

  Stream<List<PairedDevice>> get devicesChanges;

  Future<void> load();

  Future<DeviceCredential> register(String deviceName);

  bool isPaired(String deviceId);

  PairedDevice? authenticate(DeviceCredential credential);

  Future<void> revoke(String deviceId);
}

/// Keeps only the hash of each device token, so reading the store does not
/// allow impersonating a device.
class SecurePairedDeviceRepository implements PairedDeviceRepository {
  SecurePairedDeviceRepository(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const String _storageKey = 'paired_devices';
  static const int _idByteLength = 12;
  static const int _tokenByteLength = 32;

  final SecureStorageService _storage;
  final DateTime Function() _clock;
  final _changes = StreamController<List<PairedDevice>>.broadcast();
  Map<String, StoredDevice> _deviceById = const {};
  Future<void> _lastUpdate = Future.value();

  @override
  List<PairedDevice> get devices =>
      List.unmodifiable(_deviceById.values.map((stored) => stored.device));

  @override
  Stream<List<PairedDevice>> get devicesChanges => _changes.stream;

  @override
  Future<void> load() async {
    final stored = await _storage.read(_storageKey);
    if (stored == null) return;
    final entries = StoredContent.decode(stored);
    if (entries is! List<Object?>) throw StoredContent.damaged;
    final storedDevices = [
      for (final entry in entries)
        StoredDevice.tryParse(entry) ?? (throw StoredContent.damaged),
    ];
    _publish({
      for (final storedDevice in storedDevices)
        storedDevice.device.id: storedDevice,
    });
  }

  @override
  Future<DeviceCredential> register(String deviceName) async {
    final credential = DeviceCredential(
      deviceId: SecureRandom.token(_idByteLength),
      token: SecureRandom.token(_tokenByteLength),
    );
    final storedDevice = StoredDevice(
      device: PairedDevice(
        id: credential.deviceId,
        name: deviceName,
        pairedAt: _clock(),
      ),
      tokenHash: _hash(credential.token),
    );
    await _update((current) => {...current, credential.deviceId: storedDevice});
    return credential;
  }

  @override
  bool isPaired(String deviceId) => _deviceById.containsKey(deviceId);

  @override
  PairedDevice? authenticate(DeviceCredential credential) {
    final stored = _deviceById[credential.deviceId];
    if (stored == null) return null;
    if (stored.tokenHash != _hash(credential.token)) return null;
    return stored.device;
  }

  // Access ends at once, even if the updated list cannot be stored.
  @override
  Future<void> revoke(String deviceId) {
    _publish({..._deviceById}..remove(deviceId));
    return _update((current) => {...current}..remove(deviceId));
  }

  Future<void> _update(
    Map<String, StoredDevice> Function(Map<String, StoredDevice> current)
    change,
  ) {
    final update = _lastUpdate.then((_) async {
      final updated = change(_deviceById);
      await _storage.write(
        _storageKey,
        jsonEncode([for (final stored in updated.values) stored.toJson()]),
      );
      _publish(change(_deviceById));
    });
    _lastUpdate = update.then((_) {}, onError: (_) {});
    return update;
  }

  void _publish(Map<String, StoredDevice> deviceById) {
    _deviceById = deviceById;
    _changes.add(devices);
  }

  String _hash(String token) => sha256.convert(utf8.encode(token)).toString();
}
