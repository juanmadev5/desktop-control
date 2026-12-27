import 'dart:convert';
import 'dart:io';

import 'package:desktop_control/core/app_logger.dart';
import 'package:desktop_control/data/models/pairing_link_codec.dart';
import 'package:desktop_control/data/repositories/desktop_repository.dart';
import 'package:desktop_control/data/repositories/paired_device_repository.dart';
import 'package:desktop_control/data/repositories/pairing_code_repository.dart';
import 'package:desktop_control/data/repositories/remote_access_repository.dart';
import 'package:desktop_control/data/repositories/remote_desktop_repository.dart';
import 'package:desktop_control/data/services/certificate/certificate_service.dart';
import 'package:desktop_control/data/services/network/control_client_service.dart';
import 'package:desktop_control/data/services/network/control_server_service.dart';
import 'package:desktop_control/data/services/network/network_address_service.dart';
import 'package:desktop_control/domain/models/browser_action.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:desktop_control/domain/models/paired_host.dart';
import 'package:desktop_control/domain/models/pairing_offer.dart';
import 'package:desktop_control/domain/models/keyboard_key.dart';
import 'package:desktop_control/domain/models/pointer_button.dart';
import 'package:desktop_control/domain/models/remote_command.dart';
import 'package:desktop_control/domain/models/video_site.dart';
import 'package:desktop_control/domain/models/volume_state.dart';
import 'package:desktop_control/domain/use_cases/handle_remote_request.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/in_memory_secure_storage.dart';
import '../support/matchers.dart';

class _RecordingDesktop implements DesktopRepository {
  final List<String> typedTexts = [];
  VolumeState _volume = VolumeState(level: 50, isMuted: false);

  @override
  Future<VolumeState> readVolume() async => _volume;

  @override
  Future<VolumeState> changeLevel(int delta) async => _volume = VolumeState(
    level: _volume.level + delta,
    isMuted: _volume.isMuted,
  );

  @override
  Future<VolumeState> setLevel(int level) async =>
      _volume = VolumeState(level: level, isMuted: _volume.isMuted);

  @override
  Future<VolumeState> setMuted({required bool isMuted}) async =>
      _volume = VolumeState(level: _volume.level, isMuted: isMuted);

  @override
  Future<void> typeText(String text) async => typedTexts.add(text);

  final List<String> browserActions = [];

  @override
  Future<void> controlBrowser(BrowserAction action) async =>
      browserActions.add(action.name);

  @override
  Future<void> openInBrowser(String address) async =>
      browserActions.add('open $address');

  @override
  Future<void> controlVideo(VideoSite site, VideoAction action) async =>
      browserActions.add('${site.name} ${action.name}');

  final List<String> pressedKeys = [];

  @override
  Future<void> pressKeys(Set<KeyModifier> modifiers, KeyboardKey? key) async =>
      pressedKeys.add(
        [...modifiers.map((modifier) => modifier.name), ?key?.name].join('+'),
      );

  final List<String> pointerActions = [];

  @override
  Future<void> movePointer(int deltaX, int deltaY) async =>
      pointerActions.add('move $deltaX,$deltaY');

  @override
  Future<void> clickPointer(PointerButton button) async =>
      pointerActions.add('click ${button.name}');

  @override
  Future<void> scrollPointer(int notches) async =>
      pointerActions.add('scroll $notches');
}

class _LoopbackAddresses implements NetworkAddressService {
  @override
  String get hostName => 'Test PC';

  // The first address belongs to a range reserved for documentation, so it
  // stands for an interface the phone cannot reach.
  @override
  Future<List<String>> localAddresses() async => ['192.0.2.1', '127.0.0.1'];
}

class _SilentLogger implements AppLogger {
  @override
  void debug(String event, [Map<String, Object?> fields = const {}]) {}
  @override
  void info(String event, [Map<String, Object?> fields = const {}]) {}
  @override
  void warning(String event, [Map<String, Object?> fields = const {}]) {}
  @override
  void error(
    String event, {
    Map<String, Object?> fields = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

void main() {
  const client = PinnedControlClientService();
  late _RecordingDesktop desktop;
  late SecurePairedDeviceRepository pairedDevices;
  late InMemoryPairingCodeRepository pairingCodes;
  late LanRemoteAccessRepository server;
  late LanRemoteDesktopRepository phone;

  setUp(() async {
    desktop = _RecordingDesktop();
    pairedDevices = SecurePairedDeviceRepository(InMemorySecureStorage());
    pairingCodes = InMemoryPairingCodeRepository();
    final logger = _SilentLogger();
    server = LanRemoteAccessRepository(
      logger,
      TlsControlServerService(logger, requestedPort: 0),
      _LoopbackAddresses(),
    );
    phone = LanRemoteDesktopRepository(client);
    await server.start(
      await const SelfSignedCertificateService().generateIdentity(),
      HandleRemoteRequest(pairingCodes, pairedDevices, desktop),
    );
  });

  tearDown(() async {
    await phone.disconnect();
    await server.stop();
  });

  Future<PairingOffer> createOffer() async => PairingLinkCodec.decode(
    await server.createPairingLink(pairingCodes.issue()),
  );

  Future<PairedHost> pair() async {
    final offer = await createOffer();
    return PairedHost(
      endpoint: offer.endpoint,
      credential: await client.pair(offer, 'Phone'),
    );
  }

  group('given a paired phone', () {
    test('when it connects then it controls volume and text', () async {
      // Given
      await phone.connect(await pair());

      // When
      await phone.send(SetVolumeCommand(32));
      final volume = await phone.send(ChangeVolumeCommand(-2));
      final muted = await phone.send(const SetMutedCommand(isMuted: true));
      await phone.send(TypeTextCommand('¡Hola, ñandú! 😀'));

      // Then
      expect(volume, VolumeState(level: 30, isMuted: false));
      expect(muted, VolumeState(level: 30, isMuted: true));
      expect(desktop.typedTexts, ['¡Hola, ñandú! 😀']);
    });

    test('when it uses the mouse then the order is kept', () async {
      // Given
      await phone.connect(await pair());

      // When
      await phone.send(MovePointerCommand(5, -3));
      for (final button in PointerButton.values) {
        await phone.send(ClickPointerCommand(button));
      }
      await phone.send(ScrollPointerCommand(-2));

      // Then
      expect(desktop.pointerActions, [
        'move 5,-3',
        'click left',
        'click middle',
        'click right',
        'scroll -2',
      ]);
    });

    test('when it controls the browser then the order is kept', () async {
      // Given
      await phone.connect(await pair());

      // When
      for (final action in BrowserAction.values) {
        await phone.send(ControlBrowserCommand(action));
      }
      await phone.send(OpenInBrowserCommand(' ejemplo.com/ñ '));
      await phone.send(
        ControlVideoCommand(VideoSite.netflix, VideoAction.skipIntro),
      );

      // Then
      expect(desktop.browserActions, [
        for (final action in BrowserAction.values) action.name,
        'open ejemplo.com/ñ',
        'netflix skipIntro',
      ]);
    });

    test('when it presses keys then they arrive in order', () async {
      // Given
      await phone.connect(await pair());

      // When
      await phone.send(
        PressKeysCommand(const {KeyModifier.control}, KeyboardKey.c),
      );
      await phone.send(PressKeysCommand(const {KeyModifier.meta}));
      await phone.send(PressKeysCommand(const {}, KeyboardKey.mediaPlayPause));

      // Then
      expect(desktop.pressedKeys, ['control+c', 'meta', 'mediaPlayPause']);
    });

    test('when it is revoked then its open connection is closed', () async {
      // Given
      final host = await pair();
      await phone.connect(host);
      final loss = phone.connectionLosses.first;

      // When
      await pairedDevices.revoke(host.credential.deviceId);
      await server.disconnect(host.credential.deviceId);
      await loss;

      // Then
      await expectLater(
        phone.connect(host),
        throwsControlException(ControlErrorCode.unauthorized),
      );
      expect(server.connectedDeviceIds, isEmpty);
    });
  });

  group('given a used pairing code', () {
    test('when it is used again then pairing is rejected', () async {
      // Given
      final offer = await createOffer();
      await client.pair(offer, 'Phone');

      // When
      final secondPairing = client.pair(offer, 'Intruder');

      // Then
      await expectLater(
        secondPairing,
        throwsControlException(ControlErrorCode.pairingRejected),
      );
      expect(pairedDevices.devices, hasLength(1));
    });
  });

  group('given a computer with another certificate', () {
    test('when pairing then the code is never sent to it', () async {
      // Given
      final offer = await createOffer();
      final forgedOffer = PairingOffer(
        endpoint: HostEndpoint(
          name: offer.endpoint.name,
          addresses: const ['127.0.0.1'],
          port: offer.endpoint.port,
          fingerprint: '0' * 64,
        ),
        code: offer.code,
      );

      // When
      final pairing = client.pair(forgedOffer, 'Phone');

      // Then
      await expectLater(
        pairing,
        throwsControlException(ControlErrorCode.hostIdentityMismatch),
      );
      expect(pairingCodes.redeem(offer.code), isTrue);
    });
  });

  group('given an unauthenticated client', () {
    late HttpClient intruder;
    late Uri baseUri;

    setUp(() async {
      final offer = await createOffer();
      intruder = HttpClient()..badCertificateCallback = (_, _, _) => true;
      baseUri = Uri.parse('https://127.0.0.1:${offer.endpoint.port}');
    });

    tearDown(() => intruder.close(force: true));

    test('when it opens the control channel then it gets 401', () async {
      // When
      final request = await intruder.getUrl(baseUri.resolve('/v1/control'));
      final response = await request.close();

      // Then
      expect(response.statusCode, HttpStatus.unauthorized);
      expect(response.headers.value('X-Correlation-Id'), isNotEmpty);
    });

    test('when it sends an oversized pairing body then it gets 400', () async {
      // When
      final request = await intruder.postUrl(baseUri.resolve('/v1/pairing'));
      request.write(jsonEncode({'code': 'a' * 5000, 'deviceName': 'x'}));
      final response = await request.close();

      // Then
      expect(response.statusCode, HttpStatus.badRequest);
    });
  });
}
