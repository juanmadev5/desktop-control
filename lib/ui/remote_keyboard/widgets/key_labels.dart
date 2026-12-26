import '../../../domain/models/keyboard_key.dart';
import '../../../l10n/generated/app_localizations.dart';

extension KeyLabels on AppLocalizations {
  String keyLabel(KeyboardKey key) => switch (key) {
    KeyboardKey.escape => keyEscape,
    KeyboardKey.tab => keyTab,
    KeyboardKey.enter => keyEnter,
    KeyboardKey.space => keySpace,
    KeyboardKey.backspace => keyBackspace,
    KeyboardKey.insert => keyInsert,
    KeyboardKey.delete => keyDelete,
    KeyboardKey.home => keyHome,
    KeyboardKey.end => keyEnd,
    KeyboardKey.pageUp => keyPageUp,
    KeyboardKey.pageDown => keyPageDown,
    KeyboardKey.arrowUp => keyArrowUp,
    KeyboardKey.arrowDown => keyArrowDown,
    KeyboardKey.arrowLeft => keyArrowLeft,
    KeyboardKey.arrowRight => keyArrowRight,
    KeyboardKey.printScreen => keyPrintScreen,
    KeyboardKey.mediaPlayPause => playPause,
    KeyboardKey.mediaNext => nextTrack,
    KeyboardKey.mediaPrevious => previousTrack,
    KeyboardKey.numpadAdd => '+',
    KeyboardKey.numpadSubtract => '-',
    KeyboardKey(:final character, :final name) =>
      (character ?? name).toUpperCase(),
  };

  String modifierLabel(KeyModifier modifier) => switch (modifier) {
    KeyModifier.control => modifierControl,
    KeyModifier.alt => modifierAlt,
    KeyModifier.shift => modifierShift,
    KeyModifier.meta => modifierMeta,
  };
}
