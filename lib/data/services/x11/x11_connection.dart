import 'dart:ffi';

import 'package:ffi/ffi.dart';

import '../../../domain/models/control_exception.dart';
import 'x11_bindings.dart';

/// An open display that is known to accept simulated input.
class X11Connection {
  X11Connection._(this.bindings, this.display);

  /// Throws a [ControlException] with [failureCode] when input cannot be
  /// simulated on this session.
  factory X11Connection.open(ControlErrorCode failureCode) {
    final X11Bindings bindings;
    try {
      bindings = X11Bindings();
    } on ArgumentError {
      throw ControlException(failureCode, 'libX11 or libXtst is not installed');
    }
    final display = bindings.openDisplay(nullptr);
    if (display == nullptr) {
      throw ControlException(failureCode, 'No X11 display is available');
    }
    if (!_hasTestExtension(bindings, display)) {
      bindings.closeDisplay(display);
      throw ControlException(
        failureCode,
        'The X server does not support the XTEST extension',
      );
    }
    return X11Connection._(bindings, display);
  }

  final X11Bindings bindings;
  final DisplayPointer display;

  void close() => bindings.closeDisplay(display);

  static bool _hasTestExtension(X11Bindings bindings, DisplayPointer display) =>
      using((arena) {
        final ignoredOutput = arena<Int>();
        final isAvailable = bindings.queryTestExtension(
          display,
          ignoredOutput,
          ignoredOutput,
          ignoredOutput,
          ignoredOutput,
        );
        return isAvailable != 0;
      });
}
