import 'package:material_ui/material_ui.dart';

import '../../domain/models/control_exception.dart';
import '../../l10n/generated/app_localizations.dart';
import 'error_messages.dart';

/// Replaces the message on screen, so repeated failures do not queue up.
void showFailureSnackBar(BuildContext context, ControlErrorCode code) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).messageFor(code))),
    );
}
