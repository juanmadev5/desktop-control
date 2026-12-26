import 'package:desktop_control/data/services/secure_storage/secure_storage_service.dart';

class InMemorySecureStorage implements SecureStorageService {
  final Map<String, String> contentByKey = {};

  @override
  Future<String?> read(String key) async => contentByKey[key];

  @override
  Future<void> write(String key, String content) async =>
      contentByKey[key] = content;

  @override
  Future<void> delete(String key) async => contentByKey.remove(key);
}
