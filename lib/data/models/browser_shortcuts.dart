import '../../domain/models/browser_action.dart';
import '../../domain/models/keyboard_key.dart';

typedef KeyCombination = ({Set<KeyModifier> modifiers, KeyboardKey key});

/// Shortcuts shared by the browsers based on Chromium and Firefox.
abstract final class BrowserShortcuts {
  static const KeyCombination focusAddressBar = (
    modifiers: {KeyModifier.control},
    key: KeyboardKey.l,
  );

  /// Drops the ending the browser suggests, so that what was asked for is
  /// opened and not a similar address from the history.
  static const KeyCombination discardSuggestion = (
    modifiers: {},
    key: KeyboardKey.delete,
  );

  static const KeyCombination confirm = (modifiers: {}, key: KeyboardKey.enter);

  static KeyCombination of(BrowserAction action) => switch (action) {
    BrowserAction.back => const (
      modifiers: {KeyModifier.alt},
      key: KeyboardKey.arrowLeft,
    ),
    BrowserAction.forward => const (
      modifiers: {KeyModifier.alt},
      key: KeyboardKey.arrowRight,
    ),
    BrowserAction.reload => const (modifiers: {}, key: KeyboardKey.f5),
    // Ctrl+Tab may follow the order of use instead of the order on screen.
    BrowserAction.previousTab => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.pageUp,
    ),
    BrowserAction.nextTab => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.pageDown,
    ),
    BrowserAction.newTab => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.t,
    ),
    BrowserAction.closeTab => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.w,
    ),
    BrowserAction.reopenTab => const (
      modifiers: {KeyModifier.control, KeyModifier.shift},
      key: KeyboardKey.t,
    ),
    // The keypad signs are in the same place on every keyboard layout.
    BrowserAction.zoomOut => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.numpadSubtract,
    ),
    BrowserAction.zoomIn => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.numpadAdd,
    ),
    BrowserAction.resetZoom => const (
      modifiers: {KeyModifier.control},
      key: KeyboardKey.digit0,
    ),
    BrowserAction.toggleFullScreen => const (
      modifiers: {},
      key: KeyboardKey.f11,
    ),
  };
}
