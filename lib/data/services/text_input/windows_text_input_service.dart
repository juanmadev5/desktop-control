import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import 'text_input_service.dart';

/// Types text through `SendInput`, which accepts UTF-16 units directly and so
/// does not depend on the active keyboard layout.
class WindowsTextInputService implements TextInputService {
  const WindowsTextInputService();

  static const int _lineFeed = 0x0A;
  static const int _tab = 0x09;
  static const int _unitsPerBatch = 50;
  static const int _eventsPerUnit = 2;
  static const Duration _batchDelay = Duration(milliseconds: 10);

  @override
  Future<void> typeText(String text) async {
    final units = text.codeUnits;
    for (var start = 0; start < units.length; start += _unitsPerBatch) {
      _sendUnits(units.skip(start).take(_unitsPerBatch).toList());
      await Future<void>.delayed(_batchDelay);
    }
  }

  void _sendUnits(List<int> units) => using((arena) {
    final eventCount = units.length * _eventsPerUnit;
    final inputs = arena<INPUT>(eventCount);
    for (var i = 0; i < units.length; i++) {
      _fillEvent(inputs[i * _eventsPerUnit], units[i], isRelease: false);
      _fillEvent(inputs[i * _eventsPerUnit + 1], units[i], isRelease: true);
    }
    final acceptedCount = SendInput(eventCount, inputs, sizeOf<INPUT>()).value;
    if (acceptedCount != eventCount) {
      throw const ControlException(
        ControlErrorCode.textInputUnavailable,
        'Windows blocked the input, the active window may be elevated',
      );
    }
  });

  void _fillEvent(INPUT input, int unit, {required bool isRelease}) {
    input.type = INPUT_KEYBOARD;
    final releaseFlag = isRelease ? KEYEVENTF_KEYUP : 0;
    final virtualKey = switch (unit) {
      _lineFeed => VK_RETURN,
      _tab => VK_TAB,
      _ => null,
    };
    if (virtualKey != null) {
      input.ki.wVk = virtualKey;
      input.ki.dwFlags = KEYBD_EVENT_FLAGS(releaseFlag);
      return;
    }
    input.ki.wScan = unit;
    input.ki.dwFlags = KEYBD_EVENT_FLAGS(KEYEVENTF_UNICODE | releaseFlag);
  }
}
