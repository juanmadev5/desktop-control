import 'dart:async';

import 'package:dbus/dbus.dart';

/// Where every desktop offers what Wayland does not let programs do by
/// themselves. Everything goes through one object because the desktop decides
/// who is asking at the first call, and remembers permissions by application.
class DesktopPortal {
  DesktopPortal(this._bus, {required this._applicationId});

  static const String busName = 'org.freedesktop.portal.Desktop';
  static const String objectPath = '/org/freedesktop/portal/desktop';
  static const String _registryInterface =
      'org.freedesktop.host.portal.Registry';

  final DBusClient _bus;
  final String _applicationId;
  Future<void>? _identification;

  /// The name of this program in the bus, known after the first call.
  String get senderName => _bus.uniqueName;

  Future<DBusMethodSuccessResponse> call(
    String interface,
    String method,
    List<DBusValue> values, {
    DBusObjectPath? path,
  }) async {
    await (_identification ??= _identify());
    return _callDirectly(interface, method, values, path: path);
  }

  /// Identifies the application again, in case the portal has restarted.
  Future<void> identify() => _identification = _identify();

  /// The signals named [name], which are certain to arrive after [settle].
  StreamSubscription<DBusSignal> listen(
    String interface,
    String name,
    void Function(DBusSignal signal) onSignal,
  ) => DBusSignalStream(
    _bus,
    sender: busName,
    interface: interface,
    name: name,
  ).listen(onSignal);

  /// The bus answers in order, so it has handled every earlier subscription.
  Future<void> settle() => _bus.ping();

  /// It fails when the application is not in the menu or had already said who
  /// it is. In the first case the desktop guesses it from how it was started.
  Future<void> _identify() async {
    try {
      await _callDirectly(_registryInterface, 'Register', [
        DBusString(_applicationId),
        DBusDict.stringVariant(const {}),
      ]);
    } on DBusMethodResponseException {
      return;
    }
  }

  Future<DBusMethodSuccessResponse> _callDirectly(
    String interface,
    String method,
    List<DBusValue> values, {
    DBusObjectPath? path,
  }) => _bus.callMethod(
    destination: busName,
    path: path ?? DBusObjectPath(objectPath),
    interface: interface,
    name: method,
    values: values,
  );
}
