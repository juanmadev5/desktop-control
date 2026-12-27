import 'package:desktop_control/data/models/bearer_credential.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('given a credential when it is encoded then it is read back', () {
    // Given
    const credential = DeviceCredential(deviceId: 'id', token: 'token');

    // When
    final parsed = BearerCredential.tryParse(
      BearerCredential.encode(credential),
    );

    // Then
    expect(parsed?.deviceId, 'id');
    expect(parsed?.token, 'token');
  });

  for (final header in [
    null,
    '',
    'Bearer id',
    'Basic id.token',
    'Bearer a.b.c',
  ]) {
    test('given the header $header when parsing then there is none', () {
      // When
      final parsed = BearerCredential.tryParse(header);

      // Then
      expect(parsed, isNull);
    });
  }
}
