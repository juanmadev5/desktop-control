import '../../data/repositories/desktop_repository.dart';
import '../../data/repositories/paired_device_repository.dart';
import '../../data/repositories/pairing_code_repository.dart';
import '../models/control_exception.dart';
import '../models/device_credential.dart';
import '../models/paired_device.dart';
import '../models/remote_command.dart';
import '../models/remote_request_handler.dart';
import '../models/volume_state.dart';

class HandleRemoteRequest implements RemoteRequestHandler {
  const HandleRemoteRequest(
    this._pairingCodes,
    this._pairedDevices,
    this._desktop,
  );

  final PairingCodeRepository _pairingCodes;
  final PairedDeviceRepository _pairedDevices;
  final DesktopRepository _desktop;

  @override
  Future<DeviceCredential> pair({
    required String code,
    required String deviceName,
  }) async {
    final trimmedName = deviceName.trim();
    if (trimmedName.isEmpty ||
        trimmedName.length > PairedDevice.maxNameLength) {
      throw const ControlException(
        ControlErrorCode.invalidCommand,
        'The device name is empty or too long',
      );
    }
    if (!_pairingCodes.redeem(code)) {
      throw const ControlException(
        ControlErrorCode.pairingRejected,
        'The pairing code is wrong, expired or already used',
      );
    }
    return _pairedDevices.register(trimmedName);
  }

  @override
  PairedDevice authenticate(DeviceCredential credential) {
    final device = _pairedDevices.authenticate(credential);
    if (device == null) throw _unauthorized;
    return device;
  }

  @override
  Future<VolumeState?> execute(String deviceId, RemoteCommand command) async {
    if (!_pairedDevices.isPaired(deviceId)) throw _unauthorized;
    switch (command) {
      case ReadVolumeCommand():
        return _desktop.readVolume();
      case SetVolumeCommand(:final level):
        return _desktop.setLevel(level);
      case ChangeVolumeCommand(:final delta):
        return _desktop.changeLevel(delta);
      case SetMutedCommand(:final isMuted):
        return _desktop.setMuted(isMuted: isMuted);
      case TypeTextCommand(:final text):
        await _desktop.typeText(text);
        return null;
      case MovePointerCommand(:final deltaX, :final deltaY):
        await _desktop.movePointer(deltaX, deltaY);
        return null;
      case ClickPointerCommand(:final button):
        await _desktop.clickPointer(button);
        return null;
      case ScrollPointerCommand(:final notches):
        await _desktop.scrollPointer(notches);
        return null;
      case PressKeysCommand(:final modifiers, :final key):
        await _desktop.pressKeys(modifiers, key);
        return null;
      case ControlBrowserCommand(:final action):
        await _desktop.controlBrowser(action);
        return null;
      case OpenInBrowserCommand(:final address):
        await _desktop.openInBrowser(address);
        return null;
      case ControlVideoCommand(:final site, :final action):
        await _desktop.controlVideo(site, action);
        return null;
    }
  }

  static const ControlException _unauthorized = ControlException(
    ControlErrorCode.unauthorized,
    'The device is not paired',
  );
}
