import 'dart:convert';

import '../../domain/models/pointer_preferences.dart';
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
    final fields = jsonDecode(stored) as Map<String, Object?>;
    _preferences = PointerPreferences(
      sensitivity: fields[_sensitivityKey]! as int,
      acceleration: fields[_accelerationKey]! as int,
    );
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
}
