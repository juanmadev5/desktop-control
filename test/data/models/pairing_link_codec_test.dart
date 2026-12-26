import 'package:desktop_control/data/models/pairing_link_codec.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/pairing_offer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/matchers.dart';

void main() {
  final fingerprint = 'ab' * 32;

  group('given an encoded offer', () {
    test('when it is decoded then every field is preserved', () {
      // Given
      final link = PairingLinkCodec.encode(
        PairingOffer(
          endpoint: HostEndpoint(
            name: 'PC de Peña & co',
            addresses: const ['192.168.1.5', '10.0.0.2'],
            port: 47800,
            fingerprint: fingerprint,
          ),
          code: 'a-b_c',
        ),
      );

      // When
      final offer = PairingLinkCodec.decode(link);

      // Then
      expect(offer.endpoint.name, 'PC de Peña & co');
      expect(offer.endpoint.addresses, ['192.168.1.5', '10.0.0.2']);
      expect(offer.endpoint.port, 47800);
      expect(offer.endpoint.fingerprint, fingerprint);
      expect(offer.code, 'a-b_c');
    });
  });

  group('given an invalid link', () {
    final base = 'desktopcontrol://pair?address=10.0.0.2&port=1&code=c';
    final invalidLinks = [
      '',
      'https://example.com',
      base,
      '$base&fingerprint=abc',
      'desktopcontrol://pair?address=evil.example&port=1&code=c'
          '&fingerprint=$fingerprint',
      'desktopcontrol://pair?address=10.0.0.2&port=70000&code=c'
          '&fingerprint=$fingerprint',
      'desktopcontrol://pair?name=%ff&address=10.0.0.2',
    ];
    for (final link in invalidLinks) {
      test('when decoding "$link" then it is rejected', () {
        // When
        PairingOffer act() => PairingLinkCodec.decode(link);

        // Then
        expect(
          act,
          throwsControlException(ControlErrorCode.invalidPairingLink),
        );
      });
    }
  });
}
