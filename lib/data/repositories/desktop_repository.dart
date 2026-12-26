import '../../domain/models/browser_action.dart';
import '../../domain/models/control_exception.dart';
import '../../domain/models/keyboard_key.dart';
import '../../domain/models/pointer_button.dart';
import '../../domain/models/video_site.dart';
import '../../domain/models/volume_state.dart';
import '../models/browser_address.dart';
import '../models/browser_shortcuts.dart';
import '../models/video_shortcuts.dart';
import '../services/browser_window/browser_window_service.dart';
import '../services/default_browser/default_browser_service.dart';
import '../services/keyboard/keyboard_service.dart';
import '../services/pointer/pointer_service.dart';
import '../services/text_input/text_input_service.dart';
import '../services/volume/volume_service.dart';

abstract interface class DesktopRepository {
  Future<VolumeState> readVolume();

  Future<VolumeState> setLevel(int level);

  /// Raises the level by [delta], or lowers it when negative, up to its limits.
  Future<VolumeState> changeLevel(int delta);

  Future<VolumeState> setMuted({required bool isMuted});

  Future<void> typeText(String text);

  /// Presses [key] while [modifiers] are held, or only the modifiers when there
  /// is no key.
  Future<void> pressKeys(Set<KeyModifier> modifiers, KeyboardKey? key);

  Future<void> movePointer(int deltaX, int deltaY);

  Future<void> clickPointer(PointerButton button);

  Future<void> scrollPointer(int notches);

  Future<void> controlBrowser(BrowserAction action);

  /// Opens [address] in a new tab, or searches for it when it is not one.
  Future<void> openInBrowser(String address);

  Future<void> controlVideo(VideoSite site, VideoAction action);
}

class LocalDesktopRepository implements DesktopRepository {
  LocalDesktopRepository(
    this._volumeService,
    this._textInputService,
    this._keyboardService,
    this._pointerService,
    this._browserWindowService,
    this._defaultBrowserService,
  );

  final VolumeService _volumeService;
  final TextInputService _textInputService;
  final KeyboardService _keyboardService;
  final PointerService _pointerService;
  final BrowserWindowService _browserWindowService;
  final DefaultBrowserService _defaultBrowserService;

  // A new tab takes the keyboard to its address bar once it has opened.
  static const Duration _newTabDelay = Duration(milliseconds: 300);

  Future<void> _lastKeyboardUse = Future.value();

  @override
  Future<VolumeState> readVolume() => _volumeService.readVolume();

  @override
  Future<VolumeState> setLevel(int level) async {
    await _volumeService.setLevel(level);
    return _volumeService.readVolume();
  }

  @override
  Future<VolumeState> changeLevel(int delta) async {
    final volume = await _volumeService.readVolume();
    return setLevel(
      (volume.level + delta).clamp(VolumeState.minLevel, VolumeState.maxLevel),
    );
  }

  @override
  Future<VolumeState> setMuted({required bool isMuted}) async {
    await _volumeService.setMuted(isMuted: isMuted);
    return _volumeService.readVolume();
  }

  @override
  Future<void> typeText(String text) =>
      _useKeyboard(() => _textInputService.typeText(text));

  @override
  Future<void> pressKeys(Set<KeyModifier> modifiers, KeyboardKey? key) =>
      _useKeyboard(() => _keyboardService.press(modifiers, key));

  @override
  Future<void> movePointer(int deltaX, int deltaY) =>
      _pointerService.moveBy(deltaX, deltaY);

  @override
  Future<void> clickPointer(PointerButton button) =>
      _pointerService.click(button);

  @override
  Future<void> scrollPointer(int notches) => _pointerService.scroll(notches);

  @override
  Future<void> controlBrowser(BrowserAction action) => _useKeyboard(() async {
    await _browserWindowService.focus();
    await _pressCombination(BrowserShortcuts.of(action));
  });

  @override
  Future<void> openInBrowser(String address) => _useKeyboard(() async {
    if (!await _tryFocusBrowser()) {
      await _defaultBrowserService.open(BrowserAddress.toPage(address));
      return;
    }
    await _pressCombination(BrowserShortcuts.of(BrowserAction.newTab));
    await Future<void>.delayed(_newTabDelay);
    await _pressCombination(BrowserShortcuts.focusAddressBar);
    await _textInputService.typeText(address);
    await _pressCombination(BrowserShortcuts.discardSuggestion);
    await _pressCombination(BrowserShortcuts.confirm);
  });

  @override
  Future<void> controlVideo(VideoSite site, VideoAction action) =>
      _useKeyboard(() async {
        await _browserWindowService.focus(
          pageTitle: VideoShortcuts.titlePatternOf(site),
        );
        await _pressCombination(VideoShortcuts.of(site, action));
      });

  Future<bool> _tryFocusBrowser() async {
    try {
      await _browserWindowService.focus();
      return true;
    } on ControlException catch (exception) {
      if (exception.code != ControlErrorCode.browserUnavailable) rethrow;
      return false;
    }
  }

  Future<void> _pressCombination(KeyCombination combination) =>
      _keyboardService.press(combination.modifiers, combination.key);

  /// Texts and keys sent at the same time by several devices must not
  /// interleave.
  Future<void> _useKeyboard(Future<void> Function() action) {
    final use = _lastKeyboardUse.then((_) => action());
    _lastKeyboardUse = use.then((_) {}, onError: (_) {});
    return use;
  }
}
