import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../../../domain/models/control_exception.dart';
import 'default_browser_service.dart';

final class _GError extends Struct {
  @Uint32()
  external int domain;
  @Int()
  external int code;
  external Pointer<Utf8> message;
}

/// Uses GIO, which every GTK program loads and which follows the default
/// applications of the desktop.
class LinuxDefaultBrowserService implements DefaultBrowserService {
  LinuxDefaultBrowserService();

  static const String _gioLibrary = 'libgio-2.0.so.0';
  static const String _glibLibrary = 'libglib-2.0.so.0';

  late final int Function(
    Pointer<Utf8> uri,
    Pointer<Void> context,
    Pointer<Pointer<_GError>> error,
  )
  _launchDefaultForUri = DynamicLibrary.open(_gioLibrary)
      .lookupFunction<
        Int Function(Pointer<Utf8>, Pointer<Void>, Pointer<Pointer<_GError>>),
        int Function(Pointer<Utf8>, Pointer<Void>, Pointer<Pointer<_GError>>)
      >('g_app_info_launch_default_for_uri');
  late final void Function(Pointer<_GError> error) _freeError =
      DynamicLibrary.open(_glibLibrary).lookupFunction<
        Void Function(Pointer<_GError>),
        void Function(Pointer<_GError>)
      >('g_error_free');

  @override
  Future<void> open(Uri page) async => using((arena) {
    final error = arena<Pointer<_GError>>()..value = nullptr;
    final isLaunched = _launchDefaultForUri(
      page.toString().toNativeUtf8(allocator: arena),
      nullptr,
      error,
    );
    if (isLaunched != 0) return;
    throw ControlException(
      ControlErrorCode.browserUnavailable,
      'The default browser did not start: ${_takeMessage(error.value)}',
    );
  });

  String _takeMessage(Pointer<_GError> error) {
    if (error == nullptr) return 'unknown reason';
    final message = error.ref.message.toDartString();
    _freeError(error);
    return message;
  }
}
