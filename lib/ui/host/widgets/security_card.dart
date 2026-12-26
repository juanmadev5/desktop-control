import 'package:material_ui/material_ui.dart';

import '../../../domain/models/paired_host.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/endpoint_details.dart';
import '../../core/section_card.dart';

class SecurityCard extends StatelessWidget {
  const SecurityCard({required this.endpoint, super.key});

  final HostEndpoint endpoint;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return SectionCard(
      title: localizations.security,
      children: [
        Text(localizations.fingerprintExplanation),
        EndpointFingerprint(endpoint: endpoint),
      ],
    );
  }
}
