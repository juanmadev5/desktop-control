import 'dart:io';

import 'package:dbus/dbus.dart';

import '../../../domain/models/control_exception.dart';
import 'desktop_portal.dart';
import 'keyboard_layout.dart';

abstract interface class KeyboardLayoutService {
  /// The layout in use, which may change at any time. Throws a
  /// [ControlException] with [failureCode] when it is not known.
  Future<KeyboardLayout> readActive(ControlErrorCode failureCode);
}

/// Reads the layout chosen in GNOME.
class GnomeKeyboardLayoutService implements KeyboardLayoutService {
  GnomeKeyboardLayoutService(this._portal);

  static const String _settingsInterface = 'org.freedesktop.portal.Settings';
  static const String _inputSources = 'org.gnome.desktop.input-sources';
  static const String _layoutSource = 'xkb';
  static const String _variantSeparator = '+';
  static const String _optionSeparator = ',';
  static const String _defaultModel = 'pc105+inet';
  static const String _defaultLocale = 'C.UTF-8';

  // In the order the C library looks at them.
  static const List<String> _localeVariables = ['LC_ALL', 'LC_CTYPE', 'LANG'];

  final DesktopPortal _portal;
  KeyboardLayoutNames? _loadedNames;
  KeyboardLayout? _loadedLayout;

  @override
  Future<KeyboardLayout> readActive(ControlErrorCode failureCode) async {
    final names = await _readNames();
    if (names == null) {
      throw ControlException(
        failureCode,
        'The desktop does not tell the keyboard layout in use',
      );
    }
    final loadedLayout = _loadedLayout;
    if (names == _loadedNames && loadedLayout != null) return loadedLayout;
    final layout = _load(names);
    if (layout == null) {
      throw ControlException(
        failureCode,
        'The keyboard layout ${names.layout} could not be loaded',
      );
    }
    _loadedNames = names;
    _loadedLayout = layout;
    return layout;
  }

  KeyboardLayout? _load(KeyboardLayoutNames names) {
    final locale = _localeVariables
        .map((variable) => Platform.environment[variable] ?? '')
        .firstWhere((value) => value.isNotEmpty, orElse: () => _defaultLocale);
    try {
      return KeyboardLayout.load(names, locale);
    } on ArgumentError {
      return null;
    }
  }

  Future<KeyboardLayoutNames?> _readNames() async {
    final Map<String, DBusValue> settings;
    try {
      final response = await _portal.call(_settingsInterface, 'ReadAll', [
        DBusArray.string([_inputSources]),
      ]);
      final settingsByNamespace = response.values.single.asDict();
      settings =
          settingsByNamespace[const DBusString(_inputSources)]
              ?.asStringVariantDict() ??
          const {};
    } on Exception {
      return null;
    }
    final source = _activeSource(settings);
    if (source == null) return null;
    final [layout, ...variants] = source.split(_variantSeparator);
    return (
      model: settings['xkb-model']?.asString() ?? _defaultModel,
      layout: layout,
      variant: variants.join(_variantSeparator),
      options:
          settings['xkb-options']?.asStringArray().join(_optionSeparator) ?? '',
    );
  }

  /// GNOME lists first the source used last, but only once there have been
  /// several. Input methods are left out because their layout is not known.
  String? _activeSource(Map<String, DBusValue> settings) {
    final sources = _readSources(settings['sources']);
    final recentSources = _readSources(settings['mru-sources']);
    final active = recentSources.where(sources.contains).firstOrNull;
    final source = active ?? sources.firstOrNull;
    if (source == null || source.type != _layoutSource) return null;
    return source.name;
  }

  List<({String type, String name})> _readSources(DBusValue? setting) => [
    for (final source in setting?.asArray() ?? const <DBusValue>[])
      if (source.asStruct() case [final type, final name])
        (type: type.asString(), name: name.asString()),
  ];
}
