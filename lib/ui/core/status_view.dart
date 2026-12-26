import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'page_body.dart';

class ProgressStatusView extends StatelessWidget {
  const ProgressStatusView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => PageBody(
    alignment: Alignment.center,
    children: [
      const Center(child: CircularProgressIndicator()),
      Text(message, textAlign: TextAlign.center),
    ],
  );
}

class ErrorStatusView extends StatelessWidget {
  const ErrorStatusView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => PageBody(
    alignment: Alignment.center,
    children: [
      Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
      Text(message, textAlign: TextAlign.center),
      Center(
        child: FilledButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).retry),
        ),
      ),
    ],
  );
}
