import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/volume_state.dart';
import 'audio_endpoint_volume.dart';
import 'volume_service.dart';

typedef _ActivateNative = Int32 Function(
  Pointer<Void>,
  Pointer<GUID>,
  Uint32,
  Pointer<Void>,
  Pointer<Pointer<Void>>,
);
typedef _Activate = int Function(
  Pointer<Void>,
  Pointer<GUID>,
  int,
  Pointer<Void>,
  Pointer<Pointer<Void>>,
);
typedef _ReleaseNative = Uint32 Function(Pointer<Void>);
typedef _Release = int Function(Pointer<Void>);

/// Controls the default output through the Windows Core Audio COM API.
class WindowsVolumeService implements VolumeService {
  const WindowsVolumeService();

  static const int _releaseSlot = 2;
  static const int _activateSlot = 3;

  @override
  Future<VolumeState> readVolume() async => _withEndpoint(
    (endpoint) => VolumeState(
      level: (endpoint.scalar * VolumeState.maxLevel).round(),
      isMuted: endpoint.isMuted,
    ),
  );

  @override
  Future<void> setLevel(int level) async => _withEndpoint(
    (endpoint) => endpoint.scalar = level / VolumeState.maxLevel,
  );

  @override
  Future<void> setMuted({required bool isMuted}) async =>
      _withEndpoint((endpoint) => endpoint.isMuted = isMuted);

  /// Looks the endpoint up on every call so that a change of default output
  /// device is picked up immediately.
  T _withEndpoint<T>(T Function(AudioEndpointVolume endpoint) action) {
    try {
      // Fails harmlessly when the thread already joined another apartment.
      CoInitializeEx(COINIT_APARTMENTTHREADED);
      final enumerator = createInstance<IMMDeviceEnumerator>(
        MMDeviceEnumerator,
      );
      try {
        final device = enumerator.getDefaultAudioEndpoint(eRender, eMultimedia);
        if (device == null) throw _noOutputDevice;
        try {
          return _useEndpoint(device.ptr.cast(), action);
        } finally {
          device.release();
        }
      } finally {
        enumerator.release();
      }
    } on WindowsException catch (exception) {
      throw ControlException(
        ControlErrorCode.volumeUnavailable,
        'Windows could not control the volume: $exception',
      );
    }
  }

  T _useEndpoint<T>(
    Pointer<Void> device,
    T Function(AudioEndpointVolume endpoint) action,
  ) => using((arena) {
    final interfaceId = GUID(AudioEndpointVolume.interfaceId)
        .toNative(allocator: arena);
    final endpointPointer = arena<Pointer<Void>>();
    final activate = _method<_ActivateNative>(
      device,
      _activateSlot,
    ).asFunction<_Activate>();
    final status = HRESULT(
      activate(device, interfaceId, CLSCTX_ALL, nullptr, endpointPointer),
    );
    if (status.isError) throw WindowsException(status);
    final endpoint = endpointPointer.value;
    try {
      return action(AudioEndpointVolume(endpoint));
    } finally {
      _method<_ReleaseNative>(endpoint, _releaseSlot).asFunction<_Release>()(
        endpoint,
      );
    }
  });

  Pointer<NativeFunction<T>> _method<T extends Function>(
    Pointer<Void> interface,
    int slot,
  ) => Pointer<NativeFunction<T>>.fromAddress(
    interface.cast<Pointer<IntPtr>>().value[slot],
  );

  static const ControlException _noOutputDevice = ControlException(
    ControlErrorCode.volumeUnavailable,
    'Windows has no default output device',
  );
}
