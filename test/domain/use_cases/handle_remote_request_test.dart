import 'package:desktop_control/data/repositories/desktop_repository.dart';
import 'package:desktop_control/data/repositories/paired_device_repository.dart';
import 'package:desktop_control/data/repositories/pairing_code_repository.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/device_credential.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/domain/use_cases/handle_remote_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/matchers.dart';

class _MockPairingCodes extends Mock implements PairingCodeRepository {}

class _MockPairedDevices extends Mock implements PairedDeviceRepository {}

class _MockDesktop extends Mock implements DesktopRepository {}

void main() {
  const credential = DeviceCredential(deviceId: 'id', token: 'token');
  late _MockPairingCodes pairingCodes;
  late _MockPairedDevices pairedDevices;
  late _MockDesktop desktop;
  late HandleRemoteRequest sut;

  setUpAll(() => registerFallbackValue(credential));

  setUp(() {
    pairingCodes = _MockPairingCodes();
    pairedDevices = _MockPairedDevices();
    desktop = _MockDesktop();
    sut = HandleRemoteRequest(pairingCodes, pairedDevices, desktop);
  });

  group('given a rejected pairing code', () {
    test('when pairing then no device is registered', () async {
      // Given
      when(() => pairingCodes.redeem('bad')).thenReturn(false);

      // When
      final pairing = sut.pair(code: 'bad', deviceName: 'Phone');

      // Then
      await expectLater(
        pairing,
        throwsControlException(ControlErrorCode.pairingRejected),
      );
      verifyNever(() => pairedDevices.register(any()));
    });
  });

  group('given an invalid device name', () {
    test('when pairing then the code is not spent', () async {
      // When
      final pairing = sut.pair(code: 'good', deviceName: '  ');

      // Then
      await expectLater(
        pairing,
        throwsControlException(ControlErrorCode.invalidCommand),
      );
      verifyNever(() => pairingCodes.redeem(any()));
    });
  });

  group('given an unknown credential', () {
    test('when authenticating then it is unauthorized', () {
      // Given
      when(() => pairedDevices.authenticate(any())).thenReturn(null);

      // When
      Object act() => sut.authenticate(credential);

      // Then
      expect(act, throwsControlException(ControlErrorCode.unauthorized));
    });
  });

  group('given a revoked device', () {
    test('when it sends text then nothing is typed', () async {
      // Given
      when(() => pairedDevices.isPaired('id')).thenReturn(false);

      // When
      final execution = sut.execute('id', TypeTextCommand('hello'));

      // Then
      await expectLater(
        execution,
        throwsControlException(ControlErrorCode.unauthorized),
      );
      verifyNever(() => desktop.typeText(any()));
    });
  });

  group('given a paired device', () {
    test('when it sends text then it is typed', () async {
      // Given
      when(() => pairedDevices.isPaired('id')).thenReturn(true);
      when(() => desktop.typeText('hello')).thenAnswer((_) async {});

      // When
      await sut.execute('id', TypeTextCommand('hello'));

      // Then
      verify(() => desktop.typeText('hello')).called(1);
    });
  });
}
