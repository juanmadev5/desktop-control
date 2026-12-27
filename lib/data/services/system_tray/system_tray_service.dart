import 'dart:async';

import 'package:flutter/services.dart';

import '../../../domain/models/tray_menu.dart';

abstract interface class SystemTrayService {
  /// Emits when the menu option that starts or stops the server is chosen.
  Stream<void> get serverToggles;

  Future<void> update(TrayMenu menu);
}

/// Talks to the `system_tray` sources of the Linux and Windows runners, which
/// own the icon and the window. Opening and quitting never leave them.
class ChannelSystemTrayService implements SystemTrayService {
  ChannelSystemTrayService() {
    _channel.setMethodCallHandler(_handleCall);
  }

  static const MethodChannel _channel = MethodChannel(
    'com.jmdev.app.desktop_control/system_tray',
  );
  static const String _updateMethod = 'update';
  static const String _toggleServerMethod = 'toggleServer';
  static const String _tooltipKey = 'tooltip';
  static const String _openLabelKey = 'open';
  static const String _toggleServerLabelKey = 'toggleServer';
  static const String _quitLabelKey = 'quit';

  final _serverToggles = StreamController<void>.broadcast();

  @override
  Stream<void> get serverToggles => _serverToggles.stream;

  @override
  Future<void> update(TrayMenu menu) =>
      _channel.invokeMethod<void>(_updateMethod, {
        _tooltipKey: menu.tooltip,
        _openLabelKey: menu.openLabel,
        _toggleServerLabelKey: menu.toggleServerLabel,
        _quitLabelKey: menu.quitLabel,
      });

  Future<void> _handleCall(MethodCall call) async {
    if (call.method != _toggleServerMethod) throw MissingPluginException();
    _serverToggles.add(null);
  }
}
