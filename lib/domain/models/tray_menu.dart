/// Texts of the system tray icon and its menu.
class TrayMenu {
  const TrayMenu({
    required this.tooltip,
    required this.openLabel,
    required this.toggleServerLabel,
    required this.quitLabel,
  });

  final String tooltip;
  final String openLabel;
  final String toggleServerLabel;
  final String quitLabel;

  @override
  bool operator ==(Object other) =>
      other is TrayMenu &&
      other.tooltip == tooltip &&
      other.openLabel == openLabel &&
      other.toggleServerLabel == toggleServerLabel &&
      other.quitLabel == quitLabel;

  @override
  int get hashCode =>
      Object.hash(tooltip, openLabel, toggleServerLabel, quitLabel);
}
