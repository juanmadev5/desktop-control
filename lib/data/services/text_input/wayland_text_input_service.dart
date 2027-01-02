import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import '../linux/keysym.dart';
import '../wayland/keyboard_layout_service.dart';
import '../wayland/remote_desktop_session.dart';
import 'text_input_service.dart';

/// Types text with the keys of the active layout. A text with characters the
/// layout lacks is pasted instead, which replaces the clipboard.
class WaylandTextInputService implements TextInputService {
  const WaylandTextInputService(this._session, this._layouts);

  static const ControlErrorCode _failureCode =
      ControlErrorCode.textInputUnavailable;

  // Programs may lose keys that arrive faster than they handle them.
  static const Duration _keyDelay = Duration(milliseconds: 4);

  final RemoteDesktopSession _session;
  final KeyboardLayoutService _layouts;

  @override
  Future<void> typeText(String text) async {
    final layout = await _layouts.readActive(_failureCode);
    final chords = layout.chordsOf(text);
    if (chords != null) {
      for (final chord in chords) {
        await _session.pressChord(chord, _failureCode);
        await Future<void>.delayed(_keyDelay);
      }
      return;
    }
    final control = layout.chordOf(Keysym.ofModifier(KeyModifier.control));
    final paste = layout.chordOf(Keysym.ofKey(KeyboardKey.v));
    if (control == null || paste == null) {
      throw const ControlException(
        _failureCode,
        'The keyboard layout has no keys to paste with',
      );
    }
    await _session.pasteText(text, [...control, ...paste], _failureCode);
  }
}
