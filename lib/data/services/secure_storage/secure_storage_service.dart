import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../domain/models/control_exception.dart';

abstract interface class SecureStorageService {
  Future<String?> read(String key);

  Future<void> write(String key, String content);

  Future<void> delete(String key);
}

/// Backed by the Android Keystore, Windows Credential storage or the Linux
/// desktop keyring.
class PlatformSecureStorageService implements SecureStorageService {
  const PlatformSecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _guard(() => _storage.read(key: key));

  @override
  Future<void> write(String key, String content) =>
      _guard(() => _storage.write(key: key, value: content));

  @override
  Future<void> delete(String key) => _guard(() => _storage.delete(key: key));

  Future<T> _guard<T>(Future<T> Function() access) async {
    try {
      return await access();
    } on PlatformException catch (exception) {
      throw ControlException(
        ControlErrorCode.secureStorageUnavailable,
        'The secure storage failed with ${exception.code}',
      );
    }
  }
}
