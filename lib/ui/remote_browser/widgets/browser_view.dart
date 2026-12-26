import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/browser_action.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../core/failure_snack_bar.dart';
import '../../core/page_body.dart';
import '../view_models/remote_browser_cubit.dart';
import '../view_models/remote_browser_state.dart';
import 'address_card.dart';
import 'browser_actions_card.dart';

class BrowserView extends StatelessWidget {
  const BrowserView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RemoteBrowserCubit>();
    return BlocConsumer<RemoteBrowserCubit, RemoteBrowserState>(
      listener: (context, state) {
        if (state.failure case final failure?) {
          showFailureSnackBar(context, failure);
        }
      },
      builder: (context, state) => PageBody(
        children: [
          AddressCard(isOpening: state.isOpening, onOpen: cubit.open),
          BrowserActionsCard(
            rows: const [
              [BrowserAction.back, BrowserAction.reload, BrowserAction.forward],
            ],
            onPressed: cubit.run,
          ),
          BrowserActionsCard(
            title: AppLocalizations.of(context).tabs,
            rows: const [
              [BrowserAction.previousTab, BrowserAction.nextTab],
              [
                BrowserAction.newTab,
                BrowserAction.reopenTab,
                BrowserAction.closeTab,
              ],
            ],
            onPressed: cubit.run,
          ),
          BrowserActionsCard(
            rows: const [
              [
                BrowserAction.zoomOut,
                BrowserAction.resetZoom,
                BrowserAction.zoomIn,
                BrowserAction.toggleFullScreen,
              ],
            ],
            onPressed: cubit.run,
          ),
        ],
      ),
    );
  }
}
