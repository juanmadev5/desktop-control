import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/host_identity_repository.dart';
import '../../../data/repositories/paired_device_repository.dart';
import '../../../data/repositories/pairing_code_repository.dart';
import '../../../data/repositories/remote_access_repository.dart';
import '../../../data/repositories/system_tray_repository.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/paired_host.dart';
import '../../../domain/models/pairing_offer.dart';
import '../../../domain/models/remote_request_handler.dart';
import '../../../domain/models/tray_menu.dart';
import 'host_state.dart';

class HostCubit extends Cubit<HostState> {
  HostCubit({
    required this._identities,
    required this._pairedDevices,
    required this._pairingCodes,
    required this._remoteAccess,
    required this._requestHandler,
    required this._systemTray,
  }) : super(const HostStarting()) {
    _subscriptions = [
      _pairedDevices.devicesChanges.listen((_) => _handleDevicesChanged()),
      _remoteAccess.connectedDeviceIdsChanges.listen((_) => _refresh()),
      _systemTray.serverToggles.listen((_) => toggle()),
    ];
  }

  final HostIdentityRepository _identities;
  final PairedDeviceRepository _pairedDevices;
  final PairingCodeRepository _pairingCodes;
  final RemoteAccessRepository _remoteAccess;
  final RemoteRequestHandler _requestHandler;
  final SystemTrayRepository _systemTray;
  late final List<StreamSubscription<void>> _subscriptions;
  Timer? _pairingExpiry;
  String? _pairingLink;

  Future<void> start() async {
    emit(const HostStarting());
    try {
      final identity = await _identities.load();
      await _pairedDevices.load();
      await _remoteAccess.start(identity, _requestHandler);
      _emitRunning(await _remoteAccess.readEndpoint());
    } on ControlException catch (exception) {
      // It may be open already, and would keep the port from the next attempt.
      await _remoteAccess.stop();
      emit(HostUnavailable(exception.code));
    }
  }

  Future<void> stop() async {
    closePairing();
    await _remoteAccess.stop();
    emit(const HostStopped());
  }

  Future<void> toggle() => switch (state) {
    HostStarting() => Future.value(),
    HostRunning() => stop(),
    HostStopped() || HostUnavailable() => start(),
  };

  Future<void> updateTray(TrayMenu menu) => _systemTray.update(menu);

  Future<void> openPairing() async {
    final code = _pairingCodes.issue();
    try {
      _pairingLink = await _remoteAccess.createPairingLink(code);
      _pairingExpiry?.cancel();
      _pairingExpiry = Timer(PairingCode.validity, closePairing);
      await _refreshEndpoint();
    } on ControlException catch (exception) {
      closePairing();
      _refresh(failure: exception.code);
    }
  }

  void closePairing() {
    _pairingExpiry?.cancel();
    _pairingLink = null;
    _pairingCodes.discard();
    _refresh();
  }

  Future<void> revoke(String deviceId) async {
    try {
      await _pairedDevices.revoke(deviceId);
    } on ControlException catch (exception) {
      _refresh(failure: exception.code);
    } finally {
      await _remoteAccess.disconnect(deviceId);
    }
  }

  void _handleDevicesChanged() {
    final previous = state;
    final hasNewDevice =
        previous is HostRunning &&
        _pairedDevices.devices.length > previous.devices.length;
    if (hasNewDevice) {
      closePairing();
      return;
    }
    _refresh();
  }

  void _refresh({ControlErrorCode? failure}) {
    final current = state;
    if (isClosed || current is! HostRunning) return;
    _emitRunning(current.endpoint, failure: failure);
  }

  /// The computer may have joined another network since the server started.
  Future<void> _refreshEndpoint() async {
    final endpoint = await _remoteAccess.readEndpoint();
    if (isClosed || state is! HostRunning) return;
    _emitRunning(endpoint);
  }

  void _emitRunning(HostEndpoint endpoint, {ControlErrorCode? failure}) => emit(
    HostRunning(
      endpoint: endpoint,
      devices: _pairedDevices.devices,
      connectedDeviceIds: _remoteAccess.connectedDeviceIds,
      pairingLink: _pairingLink,
      failure: failure,
    ),
  );

  @override
  Future<void> close() async {
    _pairingExpiry?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _remoteAccess.stop();
    return super.close();
  }
}
