import 'package:material_ui/material_ui.dart';

import '../../domain/models/paired_host.dart';
import '../../l10n/generated/app_localizations.dart';

class LabeledValue extends StatelessWidget {
  const LabeledValue({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      SelectableText(value),
    ],
  );
}

class EndpointAddress extends StatelessWidget {
  const EndpointAddress({required this.endpoint, super.key});

  final HostEndpoint endpoint;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final addresses = endpoint.addresses
        .map((address) => '$address:${endpoint.port}')
        .join('\n');
    return LabeledValue(
      label: localizations.networkAddresses,
      value: addresses.isEmpty ? localizations.noNetworkAddress : addresses,
    );
  }
}

/// Shown identically on both ends so that people can compare it.
class EndpointFingerprint extends StatelessWidget {
  const EndpointFingerprint({required this.endpoint, super.key});

  static final RegExp _groupPattern = RegExp('.{1,4}');

  final HostEndpoint endpoint;

  @override
  Widget build(BuildContext context) => LabeledValue(
    label: AppLocalizations.of(context).certificateFingerprint,
    value: _groupPattern
        .allMatches(endpoint.fingerprint.toUpperCase())
        .map((group) => group.group(0))
        .join(' '),
  );
}
