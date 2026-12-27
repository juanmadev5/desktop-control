import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/pointer_preferences_repository.dart';
import '../../../data/repositories/remote_desktop_repository.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_button.dart';
import '../../../domain/models/pointer_preferences.dart';
import '../../../domain/models/remote_command.dart';
import 'remote_pointer_state.dart';

class RemotePointerCubit extends Cubit<RemotePointerState> {
  RemotePointerCubit(this._remoteDesktop, this._pointerPreferences)
    : super(const RemotePointerReady());

  static const double _extraGainPerSpeed = 1.5;
  static const double _maxExtraGain = 3;

  final RemoteDesktopRepository _remoteDesktop;
  final PointerPreferencesRepository _pointerPreferences;
  final List<RemoteCommand> _queue = [];
  Offset _unsentFraction = Offset.zero;
  bool _isSending = false;

  /// Moves the pointer by a finger movement of [delta] made in [elapsed].
  /// Slow movements stay precise and fast ones cross the whole screen.
  void move(Offset delta, Duration elapsed) {
    final target = _unsentFraction + delta * _gainFor(delta, elapsed);
    final deltaX = target.dx.truncate();
    final deltaY = target.dy.truncate();
    _unsentFraction = target - Offset(deltaX.toDouble(), deltaY.toDouble());
    if (deltaX == 0 && deltaY == 0) return;
    _enqueue(MovePointerCommand(_clampDelta(deltaX), _clampDelta(deltaY)));
  }

  void click(PointerButton button) => _enqueue(ClickPointerCommand(button));

  void scroll(int notches) =>
      _enqueue(ScrollPointerCommand(_clampNotches(notches)));

  double _gainFor(Offset delta, Duration elapsed) {
    final preferences = _pointerPreferences.preferences;
    final milliseconds =
        elapsed.inMicroseconds / Duration.microsecondsPerMillisecond;
    var speed = 0.0;
    if (milliseconds > 0) speed = delta.distance / milliseconds;
    final extraGain = min(speed * _extraGainPerSpeed, _maxExtraGain);
    return _fractionOf(preferences.sensitivity) *
        (1 + extraGain * _fractionOf(preferences.acceleration));
  }

  double _fractionOf(int percentage) =>
      percentage / PointerPreferences.defaultPercentage;

  /// Movements and scrolls waiting to be sent are merged, so a slow network
  /// makes them coarser instead of leaving them behind the finger.
  void _enqueue(RemoteCommand command) {
    final merged = switch ((_queue.lastOrNull, command)) {
      (final MovePointerCommand waiting, final MovePointerCommand added) =>
        MovePointerCommand(
          _clampDelta(waiting.deltaX + added.deltaX),
          _clampDelta(waiting.deltaY + added.deltaY),
        ),
      (final ScrollPointerCommand waiting, final ScrollPointerCommand added) =>
        ScrollPointerCommand(_clampNotches(waiting.notches + added.notches)),
      _ => null,
    };
    if (merged != null) _queue.removeLast();
    _queue.add(merged ?? command);
    unawaited(_sendQueue());
  }

  int _clampDelta(int delta) =>
      delta.clamp(-MovePointerCommand.maxDelta, MovePointerCommand.maxDelta);

  int _clampNotches(int notches) => notches.clamp(
    -ScrollPointerCommand.maxNotches,
    ScrollPointerCommand.maxNotches,
  );

  Future<void> _sendQueue() async {
    if (_isSending) return;
    _isSending = true;
    try {
      while (_queue.isNotEmpty) {
        await _remoteDesktop.send(_queue.removeAt(0));
      }
      if (!isClosed && state is RemotePointerFailed) {
        emit(const RemotePointerReady());
      }
    } on ControlException catch (exception) {
      _queue.clear();
      _reportFailure(exception.code);
    } finally {
      _isSending = false;
    }
  }

  /// Reports a repeated failure once, since every movement would fail alike.
  void _reportFailure(ControlErrorCode code) {
    if (isClosed) return;
    if (state case RemotePointerFailed(code: final reportedCode)
        when reportedCode == code) {
      return;
    }
    emit(RemotePointerFailed(code));
  }
}
