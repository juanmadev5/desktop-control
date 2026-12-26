/// Names shared by both ends of the control connection.
abstract final class ControlApi {
  static const int defaultPort = 47800;
  static const String pairingPath = '/v1/pairing';
  static const String controlPath = '/v1/control';
  static const String correlationIdHeader = 'X-Correlation-Id';
  static const String bearerPrefix = 'Bearer ';
  static const String credentialSeparator = '.';

  static const String codeKey = 'code';
  static const String deviceNameKey = 'deviceName';
  static const String deviceIdKey = 'deviceId';
  static const String tokenKey = 'token';
  static const String requestIdKey = 'id';
  static const String commandKey = 'command';
  static const String volumeKey = 'volume';
  static const String errorKey = 'error';
  static const String levelKey = 'level';
  static const String mutedKey = 'isMuted';

  static const Duration keepAliveInterval = Duration(seconds: 10);
}
