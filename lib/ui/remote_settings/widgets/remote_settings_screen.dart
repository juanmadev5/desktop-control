import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../core/failure_snack_bar.dart';
import '../../core/page_body.dart';
import '../view_models/remote_settings_cubit.dart';
import '../view_models/remote_settings_state.dart';
import 'paired_host_card.dart';
import 'pointer_settings_card.dart';

class RemoteSettingsScreen extends StatelessWidget {
  const RemoteSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations.openSettings)),
      body: BlocConsumer<RemoteSettingsCubit, RemoteSettingsState>(
        listener: _reactTo,
        builder: (context, state) => switch (state) {
          RemoteSettingsUnpaired() => const SizedBox.shrink(),
          RemoteSettingsPaired(:final endpoint) => PageBody(
            children: [
              const PointerSettingsCard(),
              PairedHostCard(
                endpoint: endpoint,
                onForget: context.read<RemoteSettingsCubit>().forgetHost,
              ),
            ],
          ),
        },
      ),
    );
  }

  void _reactTo(BuildContext context, RemoteSettingsState state) {
    switch (state) {
      case RemoteSettingsUnpaired():
        context.go(AppRoutes.pairing);
      case RemoteSettingsPaired(failure: final failure?):
        showFailureSnackBar(context, failure);
      case RemoteSettingsPaired():
        return;
    }
  }
}
