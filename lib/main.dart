import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'core/app_logger.dart';
import 'data/repositories/paired_host_repository.dart';
import 'data/repositories/pointer_preferences_repository.dart';
import 'di/core_module.dart';
import 'di/host_module.dart';
import 'di/remote_module.dart';
import 'domain/models/control_exception.dart';
import 'routing/app_router.dart';
import 'ui/core/fallback_error_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locator = GetIt.instance;
  registerCoreModule(locator);
  _installErrorBoundary(locator());
  runApp(DesktopControlApp(router: await _createRouterForPlatform(locator)));
}

/// Computers only get the server side and phones only get the remote side.
Future<GoRouter> _createRouterForPlatform(GetIt locator) async {
  if (Platform.isLinux || Platform.isWindows) {
    registerHostModule(locator);
    return createHostRouter(locator);
  }
  registerRemoteModule(locator);
  final logger = locator<AppLogger>();
  final pairedHosts = locator<PairedHostRepository>();
  await _loadStored(logger, 'paired_host_not_loaded', pairedHosts.load);
  await _loadStored(
    logger,
    'pointer_preferences_not_loaded',
    locator<PointerPreferencesRepository>().load,
  );
  return createRemoteRouter(locator, isPaired: pairedHosts.pairedHost != null);
}

/// Starts without the stored content rather than not starting at all.
Future<void> _loadStored(
  AppLogger logger,
  String failureEvent,
  Future<void> Function() load,
) async {
  try {
    await load();
  } on ControlException catch (exception, stackTrace) {
    logger.error(failureEvent, error: exception, stackTrace: stackTrace);
  }
}

void _installErrorBoundary(AppLogger logger) {
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    logger.error(
      'framework_error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('uncaught_error', error: error, stackTrace: stackTrace);
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const FallbackErrorView();
  }
}
