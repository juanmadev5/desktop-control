import 'dart:ffi';

import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import '../win32/windows_input.dart';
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

  void _sendUnits(List<int> units) =>
      WindowsInput.send(units.length * _eventsPerUnit, (inputs) {
        for (final (index, unit) in units.indexed) {
          final firstEvent = index * _eventsPerUnit;
          _fillEvent(inputs[firstEvent], unit, isRelease: false);
          _fillEvent(inputs[firstEvent + 1], unit, isRelease: true);
        }
      }, failureCode: ControlErrorCode.textInputUnavailable);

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
