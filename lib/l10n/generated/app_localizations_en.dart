// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Desktop Control';

  @override
  String get hostStarting => 'Starting…';

  @override
  String get pairDevice => 'Pair a phone';

  @override
  String pairingInstructions(int minutes) {
    return 'Open Desktop Control on your phone and scan this code. It works once and expires in $minutes minutes.';
  }

  @override
  String get copyPairingLink => 'Copy link';

  @override
  String get pairingLinkCopied => 'Link copied';

  @override
  String get cancel => 'Cancel';

  @override
  String get pairedDevices => 'Paired phones';

  @override
  String get noPairedDevices => 'No phone is paired yet.';

  @override
  String get deviceConnected => 'Connected';

  @override
  String get deviceDisconnected => 'Not connected';

  @override
  String get revokeDevice => 'Remove access';

  @override
  String get retry => 'Retry';

  @override
  String get scanInstructions =>
      'On your computer, open Desktop Control, choose “Pair a phone” and scan the code.';

  @override
  String get cameraUnavailable =>
      'The camera is not available. Allow its use or paste the link.';

  @override
  String get pairingLink => 'Pairing link';

  @override
  String get pairWithLink => 'Pair with link';

  @override
  String get pairingInProgress => 'Pairing…';

  @override
  String get connecting => 'Connecting…';

  @override
  String get volume => 'Volume';

  @override
  String volumeLevel(int level) {
    return '$level%';
  }

  @override
  String get mute => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get textToType => 'Type on the computer';

  @override
  String get sendText => 'Type';

  @override
  String get forgetHost => 'Unpair this computer';

  @override
  String get errorVolumeUnavailable =>
      'The computer\'s volume cannot be controlled right now.';

  @override
  String get errorTextInputUnavailable =>
      'The computer cannot receive text right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.';

  @override
  String get errorInvalidCommand =>
      'The text is empty, too long or contains characters that cannot be typed.';

  @override
  String get errorUnauthorized =>
      'This phone no longer has access. Pair it again.';

  @override
  String get errorPairingRejected =>
      'The code expired or was already used. Generate another one on the computer.';

  @override
  String get errorInvalidPairingLink => 'That is not a Desktop Control code.';

  @override
  String get errorNetworkUnavailable =>
      'The computer is not connected to any network.';

  @override
  String get errorHostUnreachable =>
      'The computer did not answer. Check that Desktop Control is open there, that both are on the same network and that the firewall allows it.';

  @override
  String get errorHostIdentityMismatch =>
      'The computer that answered is not the one you paired. The connection was blocked.';

  @override
  String get errorNotConnected => 'The connection to the computer was lost.';

  @override
  String get errorServerStartFailed =>
      'Desktop Control could not start. Another copy may already be open.';

  @override
  String get errorSecureStorageUnavailable =>
      'The system\'s secure storage is not available. Unlock your keyring and retry.';

  @override
  String get errorStoredDataDamaged =>
      'The saved data is damaged. Nothing was deleted. To start over, remove the Desktop Control data from the system\'s secure storage and pair again.';

  @override
  String get errorUnexpected =>
      'The operation could not be completed. Try again.';

  @override
  String get hostStopped => 'The server is stopped. No phone can connect.';

  @override
  String get serverStatus => 'Server';

  @override
  String get serverRunning => 'Running';

  @override
  String get startServer => 'Start server';

  @override
  String get stopServer => 'Stop server';

  @override
  String get computerName => 'Computer';

  @override
  String get networkAddresses => 'Address';

  @override
  String get noNetworkAddress => 'No network connection';

  @override
  String get security => 'Security';

  @override
  String get certificateFingerprint => 'Certificate fingerprint';

  @override
  String get fingerprintExplanation =>
      'All traffic is encrypted. Your phone shows this same fingerprint in its settings.';

  @override
  String get openSettings => 'Settings';

  @override
  String get forgetHostExplanation =>
      'To control another computer, unpair this one first.';

  @override
  String get mouse => 'Mouse';

  @override
  String get touchpadHint => 'Slide to move the pointer. Tap to click.';

  @override
  String get leftClick => 'Left click';

  @override
  String get middleClick => 'Middle click';

  @override
  String get rightClick => 'Right click';

  @override
  String get errorPointerUnavailable =>
      'The computer\'s pointer cannot be controlled right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.';

  @override
  String get scrollWheel => 'Mouse wheel';

  @override
  String percentage(int percentage) {
    return '$percentage%';
  }

  @override
  String get pointerSensitivity => 'Sensitivity';

  @override
  String get pointerSensitivityDescription =>
      'How far the pointer moves for the same finger movement.';

  @override
  String get pointerAcceleration => 'Acceleration';

  @override
  String get pointerAccelerationDescription =>
      'How much further it goes when you move the finger fast. At 0% speed makes no difference.';

  @override
  String get media => 'Media';

  @override
  String get keyboard => 'Keyboard';

  @override
  String get previousTrack => 'Previous';

  @override
  String get playPause => 'Play or pause';

  @override
  String get nextTrack => 'Next';

  @override
  String get keys => 'Keys';

  @override
  String get modifiersHint =>
      'To combine, tap one of these and then another key.';

  @override
  String heldModifiers(String modifiers) {
    return '$modifiers + …';
  }

  @override
  String get pressAlone => 'Press alone';

  @override
  String get commonKeys => 'Common';

  @override
  String get characterKeys => 'A–Z 0–9';

  @override
  String get functionKeys => 'F1–F12';

  @override
  String get modifierControl => 'Ctrl';

  @override
  String get modifierAlt => 'Alt';

  @override
  String get modifierShift => 'Shift';

  @override
  String get modifierMeta => 'Super';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyTab => 'Tab';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Space';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyInsert => 'Ins';

  @override
  String get keyDelete => 'Del';

  @override
  String get keyHome => 'Home';

  @override
  String get keyEnd => 'End';

  @override
  String get keyPageUp => 'PgUp';

  @override
  String get keyPageDown => 'PgDn';

  @override
  String get keyArrowUp => 'Up arrow';

  @override
  String get keyArrowDown => 'Down arrow';

  @override
  String get keyArrowLeft => 'Left arrow';

  @override
  String get keyArrowRight => 'Right arrow';

  @override
  String get keyPrintScreen => 'PrtSc';

  @override
  String get errorKeyboardUnavailable =>
      'The computer cannot receive that key right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.';

  @override
  String revokeDeviceQuestion(String name) {
    return 'Remove access for $name?';
  }

  @override
  String get revokeDeviceWarning =>
      'It will be disconnected now. To use it again you will have to pair it.';

  @override
  String forgetHostQuestion(String name) {
    return 'Unpair $name?';
  }

  @override
  String get forgetHostWarning =>
      'To control it again you will have to scan a new code on the computer.';

  @override
  String get forgetHostAction => 'Unpair';

  @override
  String get browser => 'Browser';

  @override
  String get addressOrSearch => 'Search or go to a page';

  @override
  String get openInNewTab => 'Open in a new tab';

  @override
  String get browserBack => 'Back';

  @override
  String get browserForward => 'Forward';

  @override
  String get browserReload => 'Reload';

  @override
  String get tabs => 'Tabs';

  @override
  String get previousTab => 'Previous';

  @override
  String get nextTab => 'Next';

  @override
  String get newTab => 'New';

  @override
  String get closeTab => 'Close';

  @override
  String get reopenTab => 'Reopen';

  @override
  String get zoomOut => 'Smaller';

  @override
  String get resetZoom => '100%';

  @override
  String get zoomIn => 'Larger';

  @override
  String get fullScreen => 'Full';

  @override
  String get errorBrowserUnavailable =>
      'No open browser was found. Go to a page to open the computer\'s default browser. On GNOME, the other browser controls need the Desktop Control extension.';

  @override
  String get volumeDown => 'Volume down';

  @override
  String get volumeUp => 'Volume up';

  @override
  String get anyPlayer => 'General';

  @override
  String get youtube => 'YouTube';

  @override
  String get netflix => 'Netflix';

  @override
  String get rewind => 'Back 10 seconds';

  @override
  String get fastForward => 'Forward 10 seconds';

  @override
  String get skipIntro => 'Skip intro';

  @override
  String get captions => 'Subtitles';

  @override
  String get slower => 'Slower';

  @override
  String get faster => 'Faster';

  @override
  String openSite(String site) {
    return 'Open $site';
  }

  @override
  String get errorVideoSiteUnavailable =>
      'No browser is showing that page. Open it, or go to its tab on the computer.';

  @override
  String get serverStopped => 'Stopped';

  @override
  String get openApp => 'Open Desktop Control';

  @override
  String get quitApp => 'Close server and quit';
}
