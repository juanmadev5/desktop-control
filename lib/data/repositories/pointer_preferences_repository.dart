import 'dart:convert';

import '../../domain/models/pointer_preferences.dart';
import '../models/stored_content.dart';
import '../services/secure_storage/secure_storage_service.dart';

abstract interface class PointerPreferencesRepository {
  PointerPreferences get preferences;

  Future<void> load();

  Future<void> save(PointerPreferences preferences);
}

class StoredPointerPreferencesRepository
    implements PointerPreferencesRepository {
  StoredPointerPreferencesRepository(this._storage);

  static const String _storageKey = 'pointer_preferences';
  static const String _sensitivityKey = 'sensitivity';
  static const String _accelerationKey = 'acceleration';

  final SecureStorageService _storage;
  PointerPreferences _preferences = PointerPreferences();

  @override
  PointerPreferences get preferences => _preferences;

  @override
  Future<void> load() async {
    final stored = await _storage.read(_storageKey);
    if (stored == null) return;
    _preferences = _decode(stored);
  }

  @override
  Future<void> save(PointerPreferences preferences) async {
    _preferences = preferences;
    await _storage.write(
      _storageKey,
      jsonEncode({
        _sensitivityKey: preferences.sensitivity,
        _accelerationKey: preferences.acceleration,
      }),
    );
  }

  PointerPreferences _decode(String stored) {
    if (StoredContent.decode(stored) case {
      _sensitivityKey:
          final int sensitivity &&
          >= PointerPreferences.minSensitivity &&
          <= PointerPreferences.maxPercentage,
      _accelerationKey:
          final int acceleration &&
          >= PointerPreferences.minAcceleration &&
          <= PointerPreferences.maxPercentage,
    }) {
      return PointerPreferences(
        sensitivity: sensitivity,
        acceleration: acceleration,
      );
    }
    throw StoredContent.damaged;
  }
}
