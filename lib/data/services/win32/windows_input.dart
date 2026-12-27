import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';

abstract final class WindowsInput {
  /// Sends the [eventCount] events that [fill] writes in a single call, so that
  /// no other input lands between them. Throws a [ControlException] with
  /// [failureCode] when Windows does not accept them all.
  static void send(
    int eventCount,
    void Function(Pointer<INPUT> inputs) fill, {
    required ControlErrorCode failureCode,
  }) => using((arena) {
    final inputs = arena<INPUT>(eventCount);
    fill(inputs);
    final acceptedCount = SendInput(eventCount, inputs, sizeOf<INPUT>()).value;
    if (acceptedCount == eventCount) return;
    throw ControlException(
      failureCode,
      'Windows blocked the input, the active window may be elevated',
    );
  });
}
