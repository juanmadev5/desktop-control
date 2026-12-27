import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

abstract interface class AppLogger {
  void debug(String event, [Map<String, Object?> fields]);
  void info(String event, [Map<String, Object?> fields]);
  void warning(String event, [Map<String, Object?> fields]);
  void error(
    String event, {
    Map<String, Object?> fields,
    Object? error,
    StackTrace? stackTrace,
  });
}

class ConsoleAppLogger implements AppLogger {
  ConsoleAppLogger()
    : _logger = Logger(
        filter: ProductionFilter(),
        printer: LogfmtPrinter(),
        level: kReleaseMode ? Level.warning : Level.debug,
      );

  static const String _eventKey = 'event';
  static const String _errorKey = 'error';

  final Logger _logger;

  @override
  void debug(String event, [Map<String, Object?> fields = const {}]) =>
      _logger.d({_eventKey: event, ...fields});

  @override
  void info(String event, [Map<String, Object?> fields = const {}]) =>
      _logger.i({_eventKey: event, ...fields});

  @override
  void warning(String event, [Map<String, Object?> fields = const {}]) =>
      _logger.w({_eventKey: event, ...fields});

  @override
  void error(
    String event, {
    Map<String, Object?> fields = const {},
    Object? error,
    StackTrace? stackTrace,
  }) => _logger.e(
    {_eventKey: event, ...fields, _errorKey: '$error'},
    error: error,
    stackTrace: stackTrace,
  );
}
