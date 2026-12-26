import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../core/app_logger.dart';
import '../data/services/secure_storage/secure_storage_service.dart';

void registerCoreModule(GetIt locator) {
  locator
    ..registerLazySingleton<AppLogger>(ConsoleAppLogger.new)
    ..registerLazySingleton<SecureStorageService>(
      () => const PlatformSecureStorageService(FlutterSecureStorage()),
    );
}
