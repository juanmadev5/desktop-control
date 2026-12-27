enum ControlErrorCode {
  volumeUnavailable,
  textInputUnavailable,
  keyboardUnavailable,
  pointerUnavailable,
  browserUnavailable,
  videoSiteUnavailable,
  invalidCommand,
  unauthorized,
  pairingRejected,
  invalidPairingLink,
  networkUnavailable,
  hostUnreachable,
  hostIdentityMismatch,
  notConnected,
  serverStartFailed,
  secureStorageUnavailable,
  storedDataDamaged,
  unexpected,
}

class ControlException implements Exception {
  const ControlException(this.code, this.message);

  final ControlErrorCode code;
  final String message;

  @override
  String toString() => 'ControlException(${code.name}): $message';
}
