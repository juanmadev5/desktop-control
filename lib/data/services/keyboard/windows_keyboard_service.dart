import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import 'keyboard_service.dart';

/// Presses keys through `SendInput`.
class WindowsKeyboardService implements KeyboardService {
  const WindowsKeyboardService();

  /// Keys that share their scan code with the numeric keypad or lack one in the
  /// original layout: without the extended flag they act as another key.
  static const Set<KeyboardKey> _extendedKeys = {
    KeyboardKey.insert,
    KeyboardKey.delete,
    KeyboardKey.home,
    KeyboardKey.end,
    KeyboardKey.pageUp,
    KeyboardKey.pageDown,
    KeyboardKey.arrowUp,
    KeyboardKey.arrowDown,
    KeyboardKey.arrowLeft,
    KeyboardKey.arrowRight,
    KeyboardKey.printScreen,
    KeyboardKey.mediaPlayPause,
    KeyboardKey.mediaNext,
    KeyboardKey.mediaPrevious,
  };

  @override
  Future<void> press(Set<KeyModifier> modifiers, KeyboardKey? key) async {
    final keys = [
      for (final modifier in modifiers)
        (
          code: _modifierCode(modifier),
          isExtended: modifier == KeyModifier.meta,
        ),
      if (key != null)
        (code: _keyCode(key), isExtended: _extendedKeys.contains(key)),
    ];
    using((arena) {
      final eventCount = keys.length * 2;
      final inputs = arena<INPUT>(eventCount);
      for (final (index, (:code, :isExtended)) in keys.indexed) {
        final extendedFlag = isExtended ? KEYEVENTF_EXTENDEDKEY : 0;
        _fillEvent(inputs[index], code, extendedFlag);
        // Released in reverse order, so the modifiers outlast the key.
        _fillEvent(
          inputs[eventCount - 1 - index],
          code,
          extendedFlag | KEYEVENTF_KEYUP,
        );
      }
      final acceptedCount = SendInput(
        eventCount,
        inputs,
        sizeOf<INPUT>(),
      ).value;
      if (acceptedCount != eventCount) {
        throw const ControlException(
          ControlErrorCode.keyboardUnavailable,
          'Windows blocked the input, the active window may be elevated',
        );
      }
    });
  }

  void _fillEvent(INPUT input, VIRTUAL_KEY code, int flags) {
    input.type = INPUT_KEYBOARD;
    input.ki.wVk = code;
    input.ki.dwFlags = KEYBD_EVENT_FLAGS(flags);
  }

  VIRTUAL_KEY _modifierCode(KeyModifier modifier) => switch (modifier) {
    KeyModifier.control => VK_CONTROL,
    KeyModifier.alt => VK_MENU,
    KeyModifier.shift => VK_SHIFT,
    KeyModifier.meta => VK_LWIN,
  };

  VIRTUAL_KEY _keyCode(KeyboardKey key) => switch (key) {
    KeyboardKey.escape => VK_ESCAPE,
    KeyboardKey.tab => VK_TAB,
    KeyboardKey.enter => VK_RETURN,
    KeyboardKey.space => VK_SPACE,
    KeyboardKey.backspace => VK_BACK,
    KeyboardKey.insert => VK_INSERT,
    KeyboardKey.delete => VK_DELETE,
    KeyboardKey.home => VK_HOME,
    KeyboardKey.end => VK_END,
    KeyboardKey.pageUp => VK_PRIOR,
    KeyboardKey.pageDown => VK_NEXT,
    KeyboardKey.arrowUp => VK_UP,
    KeyboardKey.arrowDown => VK_DOWN,
    KeyboardKey.arrowLeft => VK_LEFT,
    KeyboardKey.arrowRight => VK_RIGHT,
    KeyboardKey.printScreen => VK_SNAPSHOT,
    KeyboardKey.mediaPlayPause => VK_MEDIA_PLAY_PAUSE,
    KeyboardKey.mediaNext => VK_MEDIA_NEXT_TRACK,
    KeyboardKey.mediaPrevious => VK_MEDIA_PREV_TRACK,
    KeyboardKey.numpadAdd => VK_ADD,
    KeyboardKey.numpadSubtract => VK_SUBTRACT,
    KeyboardKey.comma => VK_OEM_COMMA,
    KeyboardKey.period => VK_OEM_PERIOD,
    KeyboardKey.f1 => VK_F1,
    KeyboardKey.f2 => VK_F2,
    KeyboardKey.f3 => VK_F3,
    KeyboardKey.f4 => VK_F4,
    KeyboardKey.f5 => VK_F5,
    KeyboardKey.f6 => VK_F6,
    KeyboardKey.f7 => VK_F7,
    KeyboardKey.f8 => VK_F8,
    KeyboardKey.f9 => VK_F9,
    KeyboardKey.f10 => VK_F10,
    KeyboardKey.f11 => VK_F11,
    KeyboardKey.f12 => VK_F12,
    // Letters and digits have their own uppercase character as key code.
    KeyboardKey(:final character) => VIRTUAL_KEY(
      character!.toUpperCase().codeUnitAt(0),
    ),
  };
}
