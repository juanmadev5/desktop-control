import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

class PairingScanner extends StatelessWidget {
  const PairingScanner({required this.onLinkScanned, super.key});

  final ValueChanged<String> onLinkScanned;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppSizes.cornerRadius),
    child: SizedBox(
      height: AppSizes.scannerHeight,
      child: MobileScanner(
        onDetect: (capture) {
          final link = capture.barcodes.firstOrNull?.rawValue;
          if (link != null) onLinkScanned(link);
        },
        errorBuilder: (context, _) => ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Text(
                AppLocalizations.of(context).cameraUnavailable,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
