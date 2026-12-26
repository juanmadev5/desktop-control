import 'package:material_ui/material_ui.dart';

import '../../../domain/models/paired_host.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/confirmation_dialog.dart';
import '../../core/endpoint_details.dart';
import '../../core/section_card.dart';

class PairedHostCard extends StatelessWidget {
  const PairedHostCard({
    required this.endpoint,
    required this.onForget,
    super.key,
  });

  final HostEndpoint endpoint;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: endpoint.name,
      children: [
        EndpointAddress(endpoint: endpoint),
        EndpointFingerprint(endpoint: endpoint),
        Text(
          localizations.forgetHostExplanation,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => _confirmForget(context),
          icon: const Icon(Icons.link_off),
          label: Text(localizations.forgetHost),
        ),
      ],
    );
  }

  Future<void> _confirmForget(BuildContext context) async {
    final localizations = AppLocalizations.of(context);
    final isConfirmed = await confirmDestructiveAction(
      context,
      title: localizations.forgetHostQuestion(endpoint.name),
      message: localizations.forgetHostWarning,
      actionLabel: localizations.forgetHostAction,
    );
    if (isConfirmed) onForget();
  }
}
