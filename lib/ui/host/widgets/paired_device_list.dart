import 'package:material_ui/material_ui.dart';

import '../../../domain/models/paired_device.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/confirmation_dialog.dart';
import '../../core/section_card.dart';

class PairedDeviceList extends StatelessWidget {
  const PairedDeviceList({
    required this.devices,
    required this.connectedDeviceIds,
    required this.onRevoke,
    required this.onPair,
    super.key,
  });

  final List<PairedDevice> devices;
  final Set<String> connectedDeviceIds;
  final ValueChanged<String> onRevoke;

  /// Null while a pairing code is already on screen.
  final VoidCallback? onPair;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: localizations.pairedDevices,
      children: [
        if (devices.isEmpty) Text(localizations.noPairedDevices),
        for (final device in devices)
          _PairedDeviceTile(
            device: device,
            isConnected: connectedDeviceIds.contains(device.id),
            onRevoke: () => _confirmRevoke(context, device),
          ),
        if (onPair case final onPair?)
          FilledButton.icon(
            onPressed: onPair,
            icon: const Icon(Icons.qr_code),
            label: Text(localizations.pairDevice),
          ),
      ],
    );
  }

  Future<void> _confirmRevoke(BuildContext context, PairedDevice device) async {
    final localizations = AppLocalizations.of(context);
    final isConfirmed = await confirmDestructiveAction(
      context,
      title: localizations.revokeDeviceQuestion(device.name),
      message: localizations.revokeDeviceWarning,
      actionLabel: localizations.revokeDevice,
    );
    if (isConfirmed) onRevoke(device.id);
  }
}

class _PairedDeviceTile extends StatelessWidget {
  const _PairedDeviceTile({
    required this.device,
    required this.isConnected,
    required this.onRevoke,
  });

  final PairedDevice device;
  final bool isConnected;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.smartphone),
      title: Text(device.name),
      subtitle: Text(
        isConnected
            ? localizations.deviceConnected
            : localizations.deviceDisconnected,
      ),
      trailing: IconButton(
        tooltip: localizations.revokeDevice,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRevoke,
      ),
    );
  }
}
