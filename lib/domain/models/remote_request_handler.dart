import 'device_credential.dart';
import 'paired_device.dart';
import 'remote_command.dart';
import 'volume_state.dart';

/// What the transport may ask of the computer on behalf of a remote device.
abstract interface class RemoteRequestHandler {
  Future<DeviceCredential> pair({
    required String code,
    required String deviceName,
  });

  PairedDevice authenticate(DeviceCredential credential);

  Future<VolumeState?> execute(String deviceId, RemoteCommand command);
}
