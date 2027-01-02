import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import '../linux/keysym.dart';
import '../wayland/keyboard_layout.dart';
import '../wayland/keyboard_layout_service.dart';
import '../wayland/remote_desktop_session.dart';
import 'keyboard_service.dart';

class WaylandKeyboardService implements KeyboardService {
  const WaylandKeyboardService(this._session, this._layouts);

  static const ControlErrorCode _failureCode =
      ControlErrorCode.keyboardUnavailable;

  final RemoteDesktopSession _session;
  final KeyboardLayoutService _layouts;

  @override
  Future<void> press(Set<KeyModifier> modifiers, KeyboardKey? key) async {
    final layout = await _layouts.readActive(_failureCode);
    // The layout may need Shift for a key that is already held with it.
    final chord = {
      for (final modifier in modifiers)
        ..._chordOf(layout, Keysym.ofModifier(modifier)),
      if (key != null) ..._chordOf(layout, Keysym.ofKey(key)),
    };
    await _session.pressChord(chord.toList(), _failureCode);
  }

  KeyChord _chordOf(KeyboardLayout layout, int keysym) =>
      layout.chordOf(keysym) ??
      (throw ControlException(
        _failureCode,
        'The keyboard layout has no key for keysym $keysym',
      ));
}
