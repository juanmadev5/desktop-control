import '../../domain/models/browser_action.dart';
import '../../domain/models/control_exception.dart';
import '../../domain/models/keyboard_key.dart';
import '../../domain/models/pointer_button.dart';
import '../../domain/models/remote_command.dart';
import '../../domain/models/video_site.dart';

enum _CommandType {
  readVolume,
  setVolume,
  changeVolume,
  setMuted,
  typeText,
  movePointer,
  clickPointer,
  scrollPointer,
  pressKeys,
  controlBrowser,
  openInBrowser,
  controlVideo,
}

abstract final class RemoteCommandCodec {
  static const String _typeKey = 'type';
  static const String _levelKey = 'level';
  static const String _deltaKey = 'delta';
  static const String _mutedKey = 'isMuted';
  static const String _textKey = 'text';
  static const String _deltaXKey = 'deltaX';
  static const String _deltaYKey = 'deltaY';
  static const String _buttonKey = 'button';
  static const String _notchesKey = 'notches';
  static const String _modifiersKey = 'modifiers';
  static const String _pressedKeyKey = 'key';
  static const String _actionKey = 'action';
  static const String _addressKey = 'address';
  static const String _siteKey = 'site';

  static Map<String, Object?> encode(RemoteCommand command) =>
      switch (command) {
        ReadVolumeCommand() => {_typeKey: _CommandType.readVolume.name},
        SetVolumeCommand(:final level) => {
          _typeKey: _CommandType.setVolume.name,
          _levelKey: level,
        },
        ChangeVolumeCommand(:final delta) => {
          _typeKey: _CommandType.changeVolume.name,
          _deltaKey: delta,
        },
        SetMutedCommand(:final isMuted) => {
          _typeKey: _CommandType.setMuted.name,
          _mutedKey: isMuted,
        },
        TypeTextCommand(:final text) => {
          _typeKey: _CommandType.typeText.name,
          _textKey: text,
        },
        MovePointerCommand(:final deltaX, :final deltaY) => {
          _typeKey: _CommandType.movePointer.name,
          _deltaXKey: deltaX,
          _deltaYKey: deltaY,
        },
        ClickPointerCommand(:final button) => {
          _typeKey: _CommandType.clickPointer.name,
          _buttonKey: button.name,
        },
        ScrollPointerCommand(:final notches) => {
          _typeKey: _CommandType.scrollPointer.name,
          _notchesKey: notches,
        },
        PressKeysCommand(:final modifiers, :final key) => {
          _typeKey: _CommandType.pressKeys.name,
          _modifiersKey: [for (final modifier in modifiers) modifier.name],
          _pressedKeyKey: ?key?.name,
        },
        ControlBrowserCommand(:final action) => {
          _typeKey: _CommandType.controlBrowser.name,
          _actionKey: action.name,
        },
        OpenInBrowserCommand(:final address) => {
          _typeKey: _CommandType.openInBrowser.name,
          _addressKey: address,
        },
        ControlVideoCommand(:final site, :final action) => {
          _typeKey: _CommandType.controlVideo.name,
          _siteKey: site.name,
          _actionKey: action.name,
        },
      };

  static RemoteCommand decode(Object? payload) {
    if (payload is! Map<String, Object?>) throw _malformed;
    final commandType = _CommandType.values.asNameMap()[payload[_typeKey]];
    return switch (commandType) {
      _CommandType.readVolume => const ReadVolumeCommand(),
      _CommandType.setVolume => SetVolumeCommand(_read(payload, _levelKey)),
      _CommandType.changeVolume => ChangeVolumeCommand(
        _read(payload, _deltaKey),
      ),
      _CommandType.setMuted => SetMutedCommand(
        isMuted: _read(payload, _mutedKey),
      ),
      _CommandType.typeText => TypeTextCommand(_read(payload, _textKey)),
      _CommandType.movePointer => MovePointerCommand(
        _read(payload, _deltaXKey),
        _read(payload, _deltaYKey),
      ),
      _CommandType.clickPointer => ClickPointerCommand(
        PointerButton.values.asNameMap()[payload[_buttonKey]] ??
            (throw _malformed),
      ),
      _CommandType.scrollPointer => ScrollPointerCommand(
        _read(payload, _notchesKey),
      ),
      _CommandType.pressKeys => _decodePressKeys(payload),
      _CommandType.controlBrowser => ControlBrowserCommand(
        BrowserAction.values.asNameMap()[payload[_actionKey]] ??
            (throw _malformed),
      ),
      _CommandType.openInBrowser => OpenInBrowserCommand(
        _read(payload, _addressKey),
      ),
      _CommandType.controlVideo => ControlVideoCommand(
        VideoSite.values.asNameMap()[payload[_siteKey]] ?? (throw _malformed),
        VideoAction.values.asNameMap()[payload[_actionKey]] ??
            (throw _malformed),
      ),
      null => throw _malformed,
    };
  }

  static PressKeysCommand _decodePressKeys(Map<String, Object?> payload) {
    final modifierByName = KeyModifier.values.asNameMap();
    final keyByName = KeyboardKey.values.asNameMap();
    final modifiers = {
      for (final name in _read<List<Object?>>(payload, _modifiersKey))
        modifierByName[name] ?? (throw _malformed),
    };
    if (!payload.containsKey(_pressedKeyKey)) {
      return PressKeysCommand(modifiers);
    }
    return PressKeysCommand(
      modifiers,
      keyByName[payload[_pressedKeyKey]] ?? (throw _malformed),
    );
  }

  static T _read<T>(Map<String, Object?> payload, String key) {
    final field = payload[key];
    if (field is! T) throw _malformed;
    return field;
  }

  static const ControlException _malformed = ControlException(
    ControlErrorCode.invalidCommand,
    'The command is malformed or unknown',
  );
}
