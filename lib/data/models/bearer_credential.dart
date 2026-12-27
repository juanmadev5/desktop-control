import '../../domain/models/device_credential.dart';

/// Carries a device credential in the authorization header of a request.
abstract final class BearerCredential {
  static const String _prefix = 'Bearer ';
  static const String _separator = '.';

  static String encode(DeviceCredential credential) =>
      '$_prefix${credential.deviceId}$_separator${credential.token}';

  static DeviceCredential? tryParse(String? header) {
    if (header == null || !header.startsWith(_prefix)) return null;
    final parts = header.substring(_prefix.length).split(_separator);
    if (parts case [final deviceId, final token]) {
      return DeviceCredential(deviceId: deviceId, token: token);
    }
    return null;
  }
}
