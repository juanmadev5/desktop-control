import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/app_theme.dart';

class PairingLinkForm extends StatefulWidget {
  const PairingLinkForm({required this.onSubmitted, super.key});

  final ValueChanged<String> onSubmitted;

  @override
  State<PairingLinkForm> createState() => _PairingLinkFormState();
}

class _PairingLinkFormState extends State<PairingLinkForm> {
  final _linkController = TextEditingController();

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.small,
      children: [
        TextField(
          controller: _linkController,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(labelText: localizations.pairingLink),
          onSubmitted: widget.onSubmitted,
        ),
        OutlinedButton(
          onPressed: () => widget.onSubmitted(_linkController.text),
          child: Text(localizations.pairWithLink),
        ),
      ],
    );
  }
}
