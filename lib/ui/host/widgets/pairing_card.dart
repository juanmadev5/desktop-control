import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/pairing_code_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';
import 'qr_code_view.dart';

class PairingCard extends StatelessWidget {
  const PairingCard({
    required this.pairingLink,
    required this.onCancel,
    super.key,
  });

  final String pairingLink;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          spacing: AppSpacing.medium,
          children: [
            Text(
              localizations.pairingInstructions(
                InMemoryPairingCodeRepository.validity.inMinutes,
              ),
              textAlign: TextAlign.center,
            ),
            QrCodeView(content: pairingLink),
            Wrap(
              spacing: AppSpacing.small,
              children: [
                TextButton(
                  onPressed: () => _copyLink(context),
                  child: Text(localizations.copyPairingLink),
                ),
                TextButton(
                  onPressed: onCancel,
                  child: Text(localizations.cancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyLink(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmation = AppLocalizations.of(context).pairingLinkCopied;
    await Clipboard.setData(ClipboardData(text: pairingLink));
    messenger.showSnackBar(SnackBar(content: Text(confirmation)));
  }
}
