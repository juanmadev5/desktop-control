import '../../domain/models/control_exception.dart';
import '../../l10n/generated/app_localizations.dart';

extension ErrorMessages on AppLocalizations {
  String messageFor(ControlErrorCode code) => switch (code) {
    ControlErrorCode.volumeUnavailable => errorVolumeUnavailable,
    ControlErrorCode.textInputUnavailable => errorTextInputUnavailable,
    ControlErrorCode.keyboardUnavailable => errorKeyboardUnavailable,
    ControlErrorCode.pointerUnavailable => errorPointerUnavailable,
    ControlErrorCode.browserUnavailable => errorBrowserUnavailable,
    ControlErrorCode.videoSiteUnavailable => errorVideoSiteUnavailable,
    ControlErrorCode.invalidCommand => errorInvalidCommand,
    ControlErrorCode.unauthorized => errorUnauthorized,
    ControlErrorCode.pairingRejected => errorPairingRejected,
    ControlErrorCode.invalidPairingLink => errorInvalidPairingLink,
    ControlErrorCode.networkUnavailable => errorNetworkUnavailable,
    ControlErrorCode.hostUnreachable => errorHostUnreachable,
    ControlErrorCode.hostIdentityMismatch => errorHostIdentityMismatch,
    ControlErrorCode.notConnected => errorNotConnected,
    ControlErrorCode.serverStartFailed => errorServerStartFailed,
    ControlErrorCode.secureStorageUnavailable => errorSecureStorageUnavailable,
    ControlErrorCode.storedDataDamaged => errorStoredDataDamaged,
    ControlErrorCode.unexpected => errorUnexpected,
  };
}
