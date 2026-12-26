import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/pointer_button.dart';
import 'pointer_service.dart';

/// Moves and clicks through `SendInput`.
class WindowsPointerService implements PointerService {
  const WindowsPointerService();

  static const int _wheelNotch = 120;
  static const int _wheelFieldBits = 32;

  @override
  Future<void> moveBy(int deltaX, int deltaY) async =>
      _send(const [MOUSEEVENTF_MOVE], deltaX: deltaX, deltaY: deltaY);

  @override
  Future<void> click(PointerButton button) async => _send(switch (button) {
    PointerButton.left => const [MOUSEEVENTF_LEFTDOWN, MOUSEEVENTF_LEFTUP],
    PointerButton.middle => const [
      MOUSEEVENTF_MIDDLEDOWN,
      MOUSEEVENTF_MIDDLEUP,
    ],
    PointerButton.right => const [MOUSEEVENTF_RIGHTDOWN, MOUSEEVENTF_RIGHTUP],
  });

  // Windows counts the wheel upwards, in a field declared as unsigned.
  @override
  Future<void> scroll(int notches) async => _send(const [
    MOUSEEVENTF_WHEEL,
  ], wheelDelta: (-notches * _wheelNotch).toUnsigned(_wheelFieldBits));

  void _send(
    List<MOUSE_EVENT_FLAGS> events, {
    int deltaX = 0,
    int deltaY = 0,
    int wheelDelta = 0,
  }) => using((arena) {
    final inputs = arena<INPUT>(events.length);
    for (var i = 0; i < events.length; i++) {
      inputs[i].type = INPUT_MOUSE;
      inputs[i].mi
        ..dx = deltaX
        ..dy = deltaY
        ..mouseData = wheelDelta
        ..dwFlags = events[i];
    }
    final acceptedCount = SendInput(
      events.length,
      inputs,
      sizeOf<INPUT>(),
    ).value;
    if (acceptedCount != events.length) {
      throw const ControlException(
        ControlErrorCode.pointerUnavailable,
        'Windows blocked the input, the active window may be elevated',
      );
    }
  });
}
