import 'package:desktop_control/data/repositories/pairing_code_repository.dart';
import 'package:desktop_control/domain/models/pairing_offer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late InMemoryPairingCodeRepository sut;

  setUp(() {
    now = DateTime(2026);
    sut = InMemoryPairingCodeRepository(clock: () => now);
  });

  group('given an issued code', () {
    test('when it is redeemed twice then only the first succeeds', () {
      // Given
      final code = sut.issue().value;

      // When
      final attempts = [sut.redeem(code), sut.redeem(code)];

      // Then
      expect(attempts, [true, false]);
    });

    test('when it is redeemed after expiring then it is rejected', () {
      // Given
      final code = sut.issue().value;
      now = now.add(PairingCode.validity);

      // When
      final isAccepted = sut.redeem(code);

      // Then
      expect(isAccepted, isFalse);
    });

    test('when another code is issued then the first stops working', () {
      // Given
      final firstCode = sut.issue().value;

      // When
      final secondCode = sut.issue().value;

      // Then
      expect(sut.redeem(firstCode), isFalse);
      expect(sut.redeem(secondCode), isTrue);
    });

    test('when it is discarded then it is rejected', () {
      // Given
      final code = sut.issue().value;

      // When
      sut.discard();

      // Then
      expect(sut.redeem(code), isFalse);
    });
  });

  group('given no issued code', () {
    test('when an empty code is redeemed then it is rejected', () {
      // Given / When
      final isAccepted = sut.redeem('');

      // Then
      expect(isAccepted, isFalse);
    });
  });
}
