@TestOn('linux')
library;

import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:desktop_control/data/services/wayland/desktop_portal.dart';
import 'package:desktop_control/data/services/wayland/remote_desktop_session.dart';
import 'package:desktop_control/domain/models/control_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_desktop_portal.dart';
import '../../../support/in_memory_secure_storage.dart';
import '../../../support/matchers.dart';

const String _tokenKey = 'remote_desktop_restore_token';
const String _applicationId = 'com.example.app';
const int _control = 29;
const int _v = 47;
const List<int> _wakingKeys = [42, -42];

void main() {
  late DBusServer server;
  late DBusClient portalClient;
  late DBusClient client;
  late FakeDesktopPortal portal;
  late InMemorySecureStorage storage;
  late PortalRemoteDesktopSession session;

  setUp(() async {
    server = DBusServer();
    final address = await server.listenAddress(
      DBusAddress.unix(dir: Directory.systemTemp),
    );
    portalClient = DBusClient(address);
    portal = FakeDesktopPortal();
    await portalClient.requestName(DesktopPortal.busName);
    await portalClient.registerObject(portal);
    client = DBusClient(address);
    storage = InMemorySecureStorage();
    session = PortalRemoteDesktopSession(
      DesktopPortal(client, applicationId: _applicationId),
      storage,
    );
  });

  tearDown(() async {
    await client.close();
    await portalClient.close();
    await server.close();
  });

  Future<void> move() =>
      session.movePointer(3, 4, ControlErrorCode.pointerUnavailable);

  test('given no session when using it then the application says who it is '
      'before anything else', () async {
    await move();

    expect(portal.methods.first, 'Register');
    expect(portal.calls.first.values.first.asString(), _applicationId);
  });

  test('given no permission yet when it is granted then its token is '
      'kept', () async {
    await move();

    expect(portal.optionsOf('SelectDevices'), isNot(contains('restore_token')));
    expect(storage.contentByKey[_tokenKey], FakeDesktopPortal.newToken);
  });

  test('given a kept token when opening the session then it is '
      'used', () async {
    storage.contentByKey[_tokenKey] = 'old-token';

    await move();

    expect(
      portal.optionsOf('SelectDevices')['restore_token']!.asString(),
      'old-token',
    );
  });

  test('given several uses at once when there is no session then only one is '
      'opened', () async {
    await Future.wait([move(), move(), move()]);

    expect(portal.count('Start'), 1);
  });

  test('given a chord when pressing it then the keys are released in '
      'reverse', () async {
    await session.pressChord([
      _control,
      _v,
    ], ControlErrorCode.keyboardUnavailable);

    expect(portal.keys, [..._wakingKeys, _control, _v, -_v, -_control]);
  });

  test('given a refusal when using it again then the desktop does not ask '
      'twice', () async {
    portal.isAllowed = false;

    for (var i = 0; i < 2; i++) {
      await expectLater(
        move(),
        throwsControlException(ControlErrorCode.pointerUnavailable),
      );
    }

    expect(portal.count('Start'), 1);
  });

  test('given a session the user has stopped when using it again then another '
      'is opened', () async {
    await move();
    await portal.closeSession();
    await client.ping(DesktopPortal.busName);

    await move();

    expect(portal.count('Start'), 2);
  });

  test('given a session that fails when using it again then another is '
      'opened', () async {
    await move();
    portal.failingMethod = 'NotifyPointerAxisDiscrete';
    await expectLater(
      session.turnWheel(1, ControlErrorCode.pointerUnavailable),
      throwsControlException(ControlErrorCode.pointerUnavailable),
    );

    await move();

    expect(portal.count('Start'), 2);
  });

  test('given no access to the clipboard when pasting then it '
      'fails', () async {
    await expectLater(
      session.pasteText('ñ', [
        _control,
        _v,
      ], ControlErrorCode.textInputUnavailable),
      throwsControlException(ControlErrorCode.textInputUnavailable),
    );
  });
}
