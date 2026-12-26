import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/endpoint_details.dart';
import '../../core/section_card.dart';
import '../view_models/host_state.dart';

class ServerStatusCard extends StatelessWidget {
  const ServerStatusCard({
    required this.state,
    required this.onStop,
    super.key,
  });

  final HostRunning state;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: localizations.serverStatus,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(localizations.serverRunning),
          trailing: OutlinedButton(
            onPressed: onStop,
            child: Text(localizations.stopServer),
          ),
        ),
        LabeledValue(
          label: localizations.computerName,
          value: state.endpoint.name,
        ),
        EndpointAddress(endpoint: state.endpoint),
      ],
    );
  }
}

class StoppedServerCard extends StatelessWidget {
  const StoppedServerCard({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: localizations.serverStatus,
      children: [
        Text(localizations.hostStopped),
        FilledButton(
          onPressed: onStart,
          child: Text(localizations.startServer),
        ),
      ],
    );
  }
}
