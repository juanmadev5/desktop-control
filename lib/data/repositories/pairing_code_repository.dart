import '../../core/secure_random.dart';
import '../../domain/models/pairing_offer.dart';

abstract interface class PairingCodeRepository {
  PairingCode issue();

  bool redeem(String code);

  void discard();
}

/// Holds at most one pairing code, valid once and for a short time.
class InMemoryPairingCodeRepository implements PairingCodeRepository {
  InMemoryPairingCodeRepository({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const Duration validity = Duration(minutes: 2);
  static const int _codeByteLength = 16;

  final DateTime Function() _clock;
  PairingCode? _activeCode;

  @override
  PairingCode issue() => _activeCode = PairingCode(
    value: SecureRandom.token(_codeByteLength),
    expiresAt: _clock().add(validity),
  );

  @override
  bool redeem(String code) {
    final activeCode = _activeCode;
    if (activeCode == null || activeCode.value != code) return false;
    _activeCode = null;
    return _clock().isBefore(activeCode.expiresAt);
  }

  @override
  void discard() => _activeCode = null;
}
