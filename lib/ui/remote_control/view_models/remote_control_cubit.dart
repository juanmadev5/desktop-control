import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/paired_host_repository.dart';
import '../../../data/repositories/remote_desktop_repository.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import '../../../domain/models/remote_command.dart';
import '../../../domain/models/video_site.dart';
import '../../../domain/models/volume_state.dart';
import 'remote_control_state.dart';

class RemoteControlCubit extends Cubit<RemoteControlState> {
  RemoteControlCubit(this._pairedHosts, this._remoteDesktop)
    : super(const RemoteControlConnecting()) {
    _lossSubscription = _remoteDesktop.connectionLosses.listen(
      (_) => _emitIfOpen(
        const RemoteControlDisconnected(ControlErrorCode.notConnected),
      ),
    );
  }

  final PairedHostRepository _pairedHosts;
  final RemoteDesktopRepository _remoteDesktop;
  late final StreamSubscription<void> _lossSubscription;
  bool _isConnecting = false;
  bool _isSendingLevel = false;
  int? _pendingLevel;
  int _stepsInFlight = 0;

  Future<void> connect() async {
    if (_isConnecting) return;
    final host = _pairedHosts.pairedHost;
    if (host == null) {
      emit(const RemoteControlUnpaired());
      return;
    }
    _isConnecting = true;
    emit(const RemoteControlConnecting());
    try {
      await _remoteDesktop.connect(host);
      _emitIfOpen(
        RemoteControlConnected(
          hostName: host.endpoint.name,
          volume: await _readVolume(),
        ),
      );
    } on ControlException catch (exception) {
      _emitIfOpen(RemoteControlDisconnected(exception.code));
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> resume() async {
    if (state is RemoteControlDisconnected) return connect();
    if (state is RemoteControlConnected) {
      await _runVolumeCommand(const ReadVolumeCommand());
    }
  }

  /// Sends at most one level at a time and always finishes with the last one
  /// requested, so dragging the slider cannot queue up stale levels.
  Future<void> setLevel(int level) async {
    final current = state;
    if (current is! RemoteControlConnected) return;
    final volume = current.volume;
    if (volume == null) return;
    _update(
      volume: VolumeState(level: level, isMuted: volume.isMuted),
    );
    _pendingLevel = level;
    if (_isSendingLevel) return;
    _isSendingLevel = true;
    try {
      while (_pendingLevel != null) {
        final nextLevel = _pendingLevel!;
        _pendingLevel = null;
        final applied = await _remoteDesktop.send(SetVolumeCommand(nextLevel));
        if (_pendingLevel == null && _stepsInFlight == 0) {
          _update(volume: applied);
        }
      }
    } on ControlException catch (exception) {
      _pendingLevel = null;
      _update(failure: exception.code);
    } finally {
      _isSendingLevel = false;
    }
  }

  /// Shows the expected level at once and corrects it with the real one after
  /// the last of several quick steps.
  Future<void> stepLevel(int delta) async {
    final current = state;
    if (current is! RemoteControlConnected) return;
    final volume = current.volume;
    if (volume == null) return;
    _update(
      volume: VolumeState(
        level: (volume.level + delta).clamp(
          VolumeState.minLevel,
          VolumeState.maxLevel,
        ),
        isMuted: volume.isMuted,
      ),
    );
    _stepsInFlight++;
    VolumeState? applied;
    ControlErrorCode? failure;
    try {
      applied = await _remoteDesktop.send(ChangeVolumeCommand(delta));
    } on ControlException catch (exception) {
      failure = exception.code;
    }
    _stepsInFlight--;
    if (failure != null) return _update(failure: failure);
    if (_stepsInFlight == 0 && !_isSendingLevel) _update(volume: applied);
  }

  Future<void> setMuted({required bool isMuted}) =>
      _runVolumeCommand(SetMutedCommand(isMuted: isMuted));

  Future<void> pressMediaKey(KeyboardKey key) =>
      _run(PressKeysCommand(const {}, key));

  Future<void> controlVideo(VideoSite site, VideoAction action) =>
      _run(ControlVideoCommand(site, action));

  Future<void> openVideoSite(VideoSite site) =>
      _run(OpenInBrowserCommand(site.address));

  /// Returns whether the computer typed the text.
  Future<bool> sendText(String text) async {
    final current = state;
    if (current is! RemoteControlConnected || current.isSendingText) {
      return false;
    }
    _update(isSendingText: true);
    try {
      await _remoteDesktop.send(TypeTextCommand(text));
      _update(isSendingText: false);
      return true;
    } on ControlException catch (exception) {
      _update(isSendingText: false, failure: exception.code);
      return false;
    }
  }

  Future<VolumeState?> _readVolume() async {
    try {
      return await _remoteDesktop.send(const ReadVolumeCommand());
    } on ControlException catch (exception) {
      if (exception.code == ControlErrorCode.volumeUnavailable) return null;
      rethrow;
    }
  }

  Future<void> _run(RemoteCommand command) async {
    try {
      await _remoteDesktop.send(command);
    } on ControlException catch (exception) {
      _update(failure: exception.code);
    }
  }

  Future<void> _runVolumeCommand(RemoteCommand command) async {
    try {
      _update(volume: await _remoteDesktop.send(command));
    } on ControlException catch (exception) {
      _update(failure: exception.code);
    }
  }

  void _update({
    VolumeState? volume,
    bool? isSendingText,
    ControlErrorCode? failure,
  }) {
    final current = state;
    if (current is! RemoteControlConnected) return;
    _emitIfOpen(
      RemoteControlConnected(
        hostName: current.hostName,
        volume: volume ?? current.volume,
        isSendingText: isSendingText ?? current.isSendingText,
        failure: failure,
      ),
    );
  }

  void _emitIfOpen(RemoteControlState nextState) {
    if (!isClosed) emit(nextState);
  }

  @override
  Future<void> close() async {
    await _lossSubscription.cancel();
    await _remoteDesktop.disconnect();
    return super.close();
  }
}
