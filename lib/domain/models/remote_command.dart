import 'browser_action.dart';
import 'control_exception.dart';
import 'keyboard_key.dart';
import 'pointer_button.dart';
import 'video_site.dart';
import 'volume_state.dart';

/// Closed list of actions a paired device may run on the computer.
sealed class RemoteCommand {
  const RemoteCommand();
}

class ReadVolumeCommand extends RemoteCommand {
  const ReadVolumeCommand();
}

class SetVolumeCommand extends RemoteCommand {
  SetVolumeCommand(this.level) {
    if (level < VolumeState.minLevel || level > VolumeState.maxLevel) {
      throw ControlException(
        ControlErrorCode.invalidCommand,
        'Volume level $level is out of range',
      );
    }
  }

  final int level;
}

/// Raises the level by [delta], or lowers it when negative, from whatever it is
/// on the computer at that moment.
class ChangeVolumeCommand extends RemoteCommand {
  ChangeVolumeCommand(this.delta) {
    if (delta.abs() > VolumeState.maxLevel) {
      throw ControlException(
        ControlErrorCode.invalidCommand,
        'Volume change $delta is out of range',
      );
    }
  }

  final int delta;
}

class SetMutedCommand extends RemoteCommand {
  const SetMutedCommand({required this.isMuted});

  final bool isMuted;
}

class TypeTextCommand extends RemoteCommand {
  TypeTextCommand(String text) : text = text.replaceAll('\r\n', '\n') {
    _checkText(
      // Tabs and line breaks are the only control characters with a key.
      this.text.replaceAll(RegExp(r'[\t\n]'), ' '),
      maxLength: maxLength,
    );
  }

  static const int maxLength = 2000;

  final String text;
}

class MovePointerCommand extends RemoteCommand {
  MovePointerCommand(this.deltaX, this.deltaY) {
    if (deltaX.abs() > maxDelta || deltaY.abs() > maxDelta) {
      throw ControlException(
        ControlErrorCode.invalidCommand,
        'Pointer movement $deltaX,$deltaY is out of range',
      );
    }
  }

  static const int maxDelta = 4000;

  final int deltaX;
  final int deltaY;
}

class ClickPointerCommand extends RemoteCommand {
  const ClickPointerCommand(this.button);

  final PointerButton button;
}

class ScrollPointerCommand extends RemoteCommand {
  ScrollPointerCommand(this.notches) {
    if (notches.abs() > maxNotches) {
      throw ControlException(
        ControlErrorCode.invalidCommand,
        'Scroll of $notches notches is out of range',
      );
    }
  }

  static const int maxNotches = 50;

  /// Positive towards the bottom of the page.
  final int notches;
}

/// Presses a key while the modifiers are held, or the modifiers by themselves.
class PressKeysCommand extends RemoteCommand {
  PressKeysCommand(this.modifiers, [this.key]) {
    if (modifiers.isEmpty && key == null) {
      throw const ControlException(
        ControlErrorCode.invalidCommand,
        'There is no key to press',
      );
    }
  }

  final Set<KeyModifier> modifiers;
  final KeyboardKey? key;
}

class ControlBrowserCommand extends RemoteCommand {
  const ControlBrowserCommand(this.action);

  final BrowserAction action;
}

/// Opens an address in a new tab, or searches for it when it is not one.
class OpenInBrowserCommand extends RemoteCommand {
  OpenInBrowserCommand(String address) : address = address.trim() {
    _checkText(this.address, maxLength: maxLength);
  }

  static const int maxLength = 2000;

  final String address;
}

class ControlVideoCommand extends RemoteCommand {
  ControlVideoCommand(this.site, this.action) {
    if (!site.actions.contains(action)) {
      throw ControlException(
        ControlErrorCode.invalidCommand,
        '${site.name} has no ${action.name} action',
      );
    }
  }

  final VideoSite site;
  final VideoAction action;
}

const int _firstPrintable = 0x20;
const int _delete = 0x7F;
const int _lastC1Control = 0x9F;
const int _firstSurrogate = 0xD800;
const int _lastSurrogate = 0xDFFF;

void _checkText(String text, {required int maxLength}) {
  if (text.isEmpty || text.length > maxLength) {
    throw ControlException(
      ControlErrorCode.invalidCommand,
      'Text length ${text.length} is out of range',
    );
  }
  if (text.runes.any(_isUnsupportedRune)) {
    throw const ControlException(
      ControlErrorCode.invalidCommand,
      'Text contains unsupported control characters',
    );
  }
}

bool _isUnsupportedRune(int rune) {
  if (rune < _firstPrintable) return true;
  if (rune >= _delete && rune <= _lastC1Control) return true;
  return rune >= _firstSurrogate && rune <= _lastSurrogate;
}
