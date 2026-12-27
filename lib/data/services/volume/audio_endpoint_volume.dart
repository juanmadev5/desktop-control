import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

typedef _SetScalarNative = Int32 Function(Pointer<Void>, Float, Pointer<GUID>);
typedef _SetScalar = int Function(Pointer<Void>, double, Pointer<GUID>);
typedef _GetScalarNative = Int32 Function(Pointer<Void>, Pointer<Float>);
typedef _GetScalar = int Function(Pointer<Void>, Pointer<Float>);
typedef _SetMuteNative = Int32 Function(Pointer<Void>, Int32, Pointer<GUID>);
typedef _SetMute = int Function(Pointer<Void>, int, Pointer<GUID>);
typedef _GetMuteNative = Int32 Function(Pointer<Void>, Pointer<Int32>);
typedef _GetMute = int Function(Pointer<Void>, Pointer<Int32>);

/// Binding to the `IAudioEndpointVolume` COM interface, which
/// `package:win32` does not ship.
class AudioEndpointVolume {
  AudioEndpointVolume(this._interface);

  static const String interfaceId = '{5CDF2C82-841E-4546-9722-0CF74078229A}';

  static const int _setMasterVolumeLevelScalarSlot = 7;
  static const int _getMasterVolumeLevelScalarSlot = 9;
  static const int _setMuteSlot = 14;
  static const int _getMuteSlot = 15;

  final Pointer<Void> _interface;

  Pointer<IntPtr> get _methodTable => _interface.cast<Pointer<IntPtr>>().value;

  Pointer<NativeFunction<T>> _method<T extends Function>(int slot) =>
      Pointer<NativeFunction<T>>.fromAddress(_methodTable[slot]);

  double get scalar => using((arena) {
    final level = arena<Float>();
    final read = _method<_GetScalarNative>(_getMasterVolumeLevelScalarSlot)
        .asFunction<_GetScalar>();
    _check(read(_interface, level));
    return level.value;
  });

  set scalar(double level) {
    final write = _method<_SetScalarNative>(_setMasterVolumeLevelScalarSlot)
        .asFunction<_SetScalar>();
    _check(write(_interface, level, nullptr));
  }

  bool get isMuted => using((arena) {
    final muted = arena<Int32>();
    final read = _method<_GetMuteNative>(_getMuteSlot).asFunction<_GetMute>();
    _check(read(_interface, muted));
    return muted.value != 0;
  });

  set isMuted(bool muted) {
    final write = _method<_SetMuteNative>(_setMuteSlot).asFunction<_SetMute>();
    _check(write(_interface, muted ? 1 : 0, nullptr));
  }

  void _check(int status) {
    final outcome = HRESULT(status);
    if (outcome.isError) throw WindowsException(outcome);
  }
}
