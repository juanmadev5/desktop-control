import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../core/error_messages.dart';
import '../../core/page_body.dart';
import '../../core/status_view.dart';
import '../view_models/remote_pairing_cubit.dart';
import '../view_models/remote_pairing_state.dart';
import 'pairing_link_form.dart';
import 'pairing_scanner.dart';

class RemotePairingScreen extends StatelessWidget {
  const RemotePairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final cubit = context.read<RemotePairingCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(localizations.appTitle)),
      body: BlocConsumer<RemotePairingCubit, RemotePairingState>(
        listener: (context, state) {
          if (state is RemotePairingCompleted) context.go(AppRoutes.control);
        },
        builder: (context, state) => switch (state) {
          RemotePairingIdle() => PageBody(
            children: [
              Text(localizations.scanInstructions, textAlign: TextAlign.center),
              PairingScanner(onLinkScanned: cubit.pair),
              PairingLinkForm(onSubmitted: cubit.pair),
            ],
          ),
          RemotePairingInProgress() || RemotePairingCompleted() =>
            ProgressStatusView(message: localizations.pairingInProgress),
          RemotePairingFailed(:final code) => ErrorStatusView(
            message: localizations.messageFor(code),
            onRetry: cubit.restart,
          ),
        },
      ),
    );
  }
}
