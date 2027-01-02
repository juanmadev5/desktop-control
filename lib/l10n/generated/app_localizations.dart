import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop Control'**
  String get appTitle;

  /// No description provided for @hostStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get hostStarting;

  /// No description provided for @pairDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair a phone'**
  String get pairDevice;

  /// No description provided for @pairingInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open Desktop Control on your phone and scan this code. It works once and expires in {minutes} minutes.'**
  String pairingInstructions(int minutes);

  /// No description provided for @copyPairingLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyPairingLink;

  /// No description provided for @pairingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get pairingLinkCopied;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @pairedDevices.
  ///
  /// In en, this message translates to:
  /// **'Paired phones'**
  String get pairedDevices;

  /// No description provided for @noPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'No phone is paired yet.'**
  String get noPairedDevices;

  /// No description provided for @deviceConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get deviceConnected;

  /// No description provided for @deviceDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get deviceDisconnected;

  /// No description provided for @revokeDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get revokeDevice;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'On your computer, open Desktop Control, choose “Pair a phone” and scan the code.'**
  String get scanInstructions;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Allow its use or paste the link.'**
  String get cameraUnavailable;

  /// No description provided for @pairingLink.
  ///
  /// In en, this message translates to:
  /// **'Pairing link'**
  String get pairingLink;

  /// No description provided for @pairWithLink.
  ///
  /// In en, this message translates to:
  /// **'Pair with link'**
  String get pairWithLink;

  /// No description provided for @pairingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Pairing…'**
  String get pairingInProgress;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @volumeLevel.
  ///
  /// In en, this message translates to:
  /// **'{level}%'**
  String volumeLevel(int level);

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @textToType.
  ///
  /// In en, this message translates to:
  /// **'Type on the computer'**
  String get textToType;

  /// No description provided for @sendText.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get sendText;

  /// No description provided for @forgetHost.
  ///
  /// In en, this message translates to:
  /// **'Unpair this computer'**
  String get forgetHost;

  /// No description provided for @errorVolumeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The computer\'s volume cannot be controlled right now.'**
  String get errorVolumeUnavailable;

  /// No description provided for @errorTextInputUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The computer cannot receive text right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.'**
  String get errorTextInputUnavailable;

  /// No description provided for @errorInvalidCommand.
  ///
  /// In en, this message translates to:
  /// **'The text is empty, too long or contains characters that cannot be typed.'**
  String get errorInvalidCommand;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer has access. Pair it again.'**
  String get errorUnauthorized;

  /// No description provided for @errorPairingRejected.
  ///
  /// In en, this message translates to:
  /// **'The code expired or was already used. Generate another one on the computer.'**
  String get errorPairingRejected;

  /// No description provided for @errorInvalidPairingLink.
  ///
  /// In en, this message translates to:
  /// **'That is not a Desktop Control code.'**
  String get errorInvalidPairingLink;

  /// No description provided for @errorNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The computer is not connected to any network.'**
  String get errorNetworkUnavailable;

  /// No description provided for @errorHostUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The computer did not answer. Check that Desktop Control is open there, that both are on the same network and that the firewall allows it.'**
  String get errorHostUnreachable;

  /// No description provided for @errorHostIdentityMismatch.
  ///
  /// In en, this message translates to:
  /// **'The computer that answered is not the one you paired. The connection was blocked.'**
  String get errorHostIdentityMismatch;

  /// No description provided for @errorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'The connection to the computer was lost.'**
  String get errorNotConnected;

  /// No description provided for @errorServerStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Desktop Control could not start. Another copy may already be open.'**
  String get errorServerStartFailed;

  /// No description provided for @errorSecureStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The system\'s secure storage is not available. Unlock your keyring and retry.'**
  String get errorSecureStorageUnavailable;

  /// No description provided for @errorStoredDataDamaged.
  ///
  /// In en, this message translates to:
  /// **'The saved data is damaged. Nothing was deleted. To start over, remove the Desktop Control data from the system\'s secure storage and pair again.'**
  String get errorStoredDataDamaged;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The operation could not be completed. Try again.'**
  String get errorUnexpected;

  /// No description provided for @hostStopped.
  ///
  /// In en, this message translates to:
  /// **'The server is stopped. No phone can connect.'**
  String get hostStopped;

  /// No description provided for @serverStatus.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverStatus;

  /// No description provided for @serverRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get serverRunning;

  /// No description provided for @startServer.
  ///
  /// In en, this message translates to:
  /// **'Start server'**
  String get startServer;

  /// No description provided for @stopServer.
  ///
  /// In en, this message translates to:
  /// **'Stop server'**
  String get stopServer;

  /// No description provided for @computerName.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get computerName;

  /// No description provided for @networkAddresses.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get networkAddresses;

  /// No description provided for @noNetworkAddress.
  ///
  /// In en, this message translates to:
  /// **'No network connection'**
  String get noNetworkAddress;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @certificateFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Certificate fingerprint'**
  String get certificateFingerprint;

  /// No description provided for @fingerprintExplanation.
  ///
  /// In en, this message translates to:
  /// **'All traffic is encrypted. Your phone shows this same fingerprint in its settings.'**
  String get fingerprintExplanation;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// No description provided for @forgetHostExplanation.
  ///
  /// In en, this message translates to:
  /// **'To control another computer, unpair this one first.'**
  String get forgetHostExplanation;

  /// No description provided for @mouse.
  ///
  /// In en, this message translates to:
  /// **'Mouse'**
  String get mouse;

  /// No description provided for @touchpadHint.
  ///
  /// In en, this message translates to:
  /// **'Slide to move the pointer. Tap to click.'**
  String get touchpadHint;

  /// No description provided for @leftClick.
  ///
  /// In en, this message translates to:
  /// **'Left click'**
  String get leftClick;

  /// No description provided for @middleClick.
  ///
  /// In en, this message translates to:
  /// **'Middle click'**
  String get middleClick;

  /// No description provided for @rightClick.
  ///
  /// In en, this message translates to:
  /// **'Right click'**
  String get rightClick;

  /// No description provided for @errorPointerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The computer\'s pointer cannot be controlled right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.'**
  String get errorPointerUnavailable;

  /// No description provided for @scrollWheel.
  ///
  /// In en, this message translates to:
  /// **'Mouse wheel'**
  String get scrollWheel;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'{percentage}%'**
  String percentage(int percentage);

  /// No description provided for @pointerSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get pointerSensitivity;

  /// No description provided for @pointerSensitivityDescription.
  ///
  /// In en, this message translates to:
  /// **'How far the pointer moves for the same finger movement.'**
  String get pointerSensitivityDescription;

  /// No description provided for @pointerAcceleration.
  ///
  /// In en, this message translates to:
  /// **'Acceleration'**
  String get pointerAcceleration;

  /// No description provided for @pointerAccelerationDescription.
  ///
  /// In en, this message translates to:
  /// **'How much further it goes when you move the finger fast. At 0% speed makes no difference.'**
  String get pointerAccelerationDescription;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @keyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get keyboard;

  /// No description provided for @previousTrack.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousTrack;

  /// No description provided for @playPause.
  ///
  /// In en, this message translates to:
  /// **'Play or pause'**
  String get playPause;

  /// No description provided for @nextTrack.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextTrack;

  /// No description provided for @keys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get keys;

  /// No description provided for @modifiersHint.
  ///
  /// In en, this message translates to:
  /// **'To combine, tap one of these and then another key.'**
  String get modifiersHint;

  /// No description provided for @heldModifiers.
  ///
  /// In en, this message translates to:
  /// **'{modifiers} + …'**
  String heldModifiers(String modifiers);

  /// No description provided for @pressAlone.
  ///
  /// In en, this message translates to:
  /// **'Press alone'**
  String get pressAlone;

  /// No description provided for @commonKeys.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get commonKeys;

  /// No description provided for @characterKeys.
  ///
  /// In en, this message translates to:
  /// **'A–Z 0–9'**
  String get characterKeys;

  /// No description provided for @functionKeys.
  ///
  /// In en, this message translates to:
  /// **'F1–F12'**
  String get functionKeys;

  /// No description provided for @modifierControl.
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get modifierControl;

  /// No description provided for @modifierAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get modifierAlt;

  /// No description provided for @modifierShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get modifierShift;

  /// No description provided for @modifierMeta.
  ///
  /// In en, this message translates to:
  /// **'Super'**
  String get modifierMeta;

  /// No description provided for @keyEscape.
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get keyEscape;

  /// No description provided for @keyTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get keyTab;

  /// No description provided for @keyEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get keyEnter;

  /// No description provided for @keySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// No description provided for @keyBackspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get keyBackspace;

  /// No description provided for @keyInsert.
  ///
  /// In en, this message translates to:
  /// **'Ins'**
  String get keyInsert;

  /// No description provided for @keyDelete.
  ///
  /// In en, this message translates to:
  /// **'Del'**
  String get keyDelete;

  /// No description provided for @keyHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get keyHome;

  /// No description provided for @keyEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get keyEnd;

  /// No description provided for @keyPageUp.
  ///
  /// In en, this message translates to:
  /// **'PgUp'**
  String get keyPageUp;

  /// No description provided for @keyPageDown.
  ///
  /// In en, this message translates to:
  /// **'PgDn'**
  String get keyPageDown;

  /// No description provided for @keyArrowUp.
  ///
  /// In en, this message translates to:
  /// **'Up arrow'**
  String get keyArrowUp;

  /// No description provided for @keyArrowDown.
  ///
  /// In en, this message translates to:
  /// **'Down arrow'**
  String get keyArrowDown;

  /// No description provided for @keyArrowLeft.
  ///
  /// In en, this message translates to:
  /// **'Left arrow'**
  String get keyArrowLeft;

  /// No description provided for @keyArrowRight.
  ///
  /// In en, this message translates to:
  /// **'Right arrow'**
  String get keyArrowRight;

  /// No description provided for @keyPrintScreen.
  ///
  /// In en, this message translates to:
  /// **'PrtSc'**
  String get keyPrintScreen;

  /// No description provided for @errorKeyboardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The computer cannot receive that key right now. On Linux, accept the remote desktop request on its screen and retry; on Windows, the active window must not be running as administrator.'**
  String get errorKeyboardUnavailable;

  /// No description provided for @revokeDeviceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove access for {name}?'**
  String revokeDeviceQuestion(String name);

  /// No description provided for @revokeDeviceWarning.
  ///
  /// In en, this message translates to:
  /// **'It will be disconnected now. To use it again you will have to pair it.'**
  String get revokeDeviceWarning;

  /// No description provided for @forgetHostQuestion.
  ///
  /// In en, this message translates to:
  /// **'Unpair {name}?'**
  String forgetHostQuestion(String name);

  /// No description provided for @forgetHostWarning.
  ///
  /// In en, this message translates to:
  /// **'To control it again you will have to scan a new code on the computer.'**
  String get forgetHostWarning;

  /// No description provided for @forgetHostAction.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get forgetHostAction;

  /// No description provided for @browser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get browser;

  /// No description provided for @addressOrSearch.
  ///
  /// In en, this message translates to:
  /// **'Search or go to a page'**
  String get addressOrSearch;

  /// No description provided for @openInNewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in a new tab'**
  String get openInNewTab;

  /// No description provided for @browserBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get browserBack;

  /// No description provided for @browserForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get browserForward;

  /// No description provided for @browserReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get browserReload;

  /// No description provided for @tabs.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabs;

  /// No description provided for @previousTab.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousTab;

  /// No description provided for @nextTab.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextTab;

  /// No description provided for @newTab.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newTab;

  /// No description provided for @closeTab.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTab;

  /// No description provided for @reopenTab.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopenTab;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get zoomOut;

  /// No description provided for @resetZoom.
  ///
  /// In en, this message translates to:
  /// **'100%'**
  String get resetZoom;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get zoomIn;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get fullScreen;

  /// No description provided for @errorBrowserUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No open browser was found. Go to a page to open the computer\'s default browser. On GNOME, the other browser controls need the Desktop Control extension.'**
  String get errorBrowserUnavailable;

  /// No description provided for @volumeDown.
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get volumeDown;

  /// No description provided for @volumeUp.
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get volumeUp;

  /// No description provided for @anyPlayer.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get anyPlayer;

  /// No description provided for @youtube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get youtube;

  /// No description provided for @netflix.
  ///
  /// In en, this message translates to:
  /// **'Netflix'**
  String get netflix;

  /// No description provided for @rewind.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get rewind;

  /// No description provided for @fastForward.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get fastForward;

  /// No description provided for @skipIntro.
  ///
  /// In en, this message translates to:
  /// **'Skip intro'**
  String get skipIntro;

  /// No description provided for @captions.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get captions;

  /// No description provided for @slower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get slower;

  /// No description provided for @faster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get faster;

  /// No description provided for @openSite.
  ///
  /// In en, this message translates to:
  /// **'Open {site}'**
  String openSite(String site);

  /// No description provided for @errorVideoSiteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No browser is showing that page. Open it, or go to its tab on the computer.'**
  String get errorVideoSiteUnavailable;

  /// No description provided for @serverStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get serverStopped;

  /// No description provided for @openApp.
  ///
  /// In en, this message translates to:
  /// **'Open Desktop Control'**
  String get openApp;

  /// No description provided for @quitApp.
  ///
  /// In en, this message translates to:
  /// **'Close server and quit'**
  String get quitApp;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
