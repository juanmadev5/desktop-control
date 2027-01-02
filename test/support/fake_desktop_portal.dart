import 'package:dbus/dbus.dart';
import 'package:desktop_control/data/services/wayland/desktop_portal.dart';

/// Answers like the remote desktop portal, and records what it is asked.
class FakeDesktopPortal extends DBusObject {
  FakeDesktopPortal() : super(DBusObjectPath(DesktopPortal.objectPath));

  static const String newToken = 'new-token';
  static const int _granted = 0;
  static const int _denied = 1;

  final List<DBusMethodCall> calls = [];
  bool isAllowed = true;
  String? failingMethod;
  DBusObjectPath? _session;

  List<String> get methods => [for (final call in calls) call.name];

  /// The kernel codes of the keys, negative when they are released.
  List<int> get keys => [
    for (final call in calls)
      if (call.name == 'NotifyKeyboardKeycode')
        call.values[3].asUint32() == 1
            ? call.values[2].asInt32()
            : -call.values[2].asInt32(),
  ];

  int count(String method) => methods.where((name) => name == method).length;

  Map<String, DBusValue> optionsOf(String method) => calls
      .lastWhere((call) => call.name == method)
      .values
      .last
      .asStringVariantDict();

  Future<void> closeSession() async => client!.emitSignal(
    path: _session!,
    interface: 'org.freedesktop.portal.Session',
    name: 'Closed',
    values: [DBusDict.stringVariant(const {})],
  );

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall call) async {
    calls.add(call);
    if (call.name == failingMethod) return DBusMethodErrorResponse.failed();
    switch (call.name) {
      case 'CreateSession':
        final token = optionsOf(call.name)['session_handle_token']!.asString();
        _session = DBusObjectPath('${DesktopPortal.objectPath}/session/$token');
        return _respond(call, {'session_handle': DBusString(_session!.value)});
      case 'SelectDevices':
        return _respond(call, const {});
      case 'Start':
        if (!isAllowed) return _respond(call, const {}, result: _denied);
        return _respond(call, const {
          'devices': DBusUint32(3),
          'clipboard_enabled': DBusBoolean(false),
          'restore_token': DBusString(newToken),
        });
      default:
        return DBusMethodSuccessResponse();
    }
  }

  Future<DBusMethodResponse> _respond(
    DBusMethodCall call,
    Map<String, DBusValue> details, {
    int result = _granted,
  }) async {
    final sender = call.sender!.substring(1).replaceAll('.', '_');
    final token = optionsOf(call.name)['handle_token']!.asString();
    final request = DBusObjectPath(
      '${DesktopPortal.objectPath}/request/$sender/$token',
    );
    await client!.emitSignal(
      path: request,
      interface: 'org.freedesktop.portal.Request',
      name: 'Response',
      values: [DBusUint32(result), DBusDict.stringVariant(details)],
    );
    return DBusMethodSuccessResponse([request]);
  }
}
