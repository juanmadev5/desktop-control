import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../core/error_messages.dart';
import '../../core/failure_snack_bar.dart';
import '../../core/page_body.dart';
import '../../core/status_view.dart';
import '../view_models/host_cubit.dart';
import '../view_models/host_state.dart';
import 'paired_device_list.dart';
import 'pairing_card.dart';
import 'security_card.dart';
import 'server_status_card.dart';

class HostScreen extends StatelessWidget {
  const HostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      body: BlocConsumer<HostCubit, HostState>(
        listener: _showFailure,
        builder: (context, state) => switch (state) {
          HostStarting() => ProgressStatusView(
            message: localizations.hostStarting,
          ),
          HostUnavailable(:final code) => ErrorStatusView(
            message: localizations.messageFor(code),
            onRetry: context.read<HostCubit>().start,
          ),
          HostStopped() => PageBody(
            children: [
              StoppedServerCard(onStart: context.read<HostCubit>().start),
            ],
          ),
          HostRunning() => _RunningHost(state: state),
        },
      ),
    );
  }

  void _showFailure(BuildContext context, HostState state) {
    if (state case HostRunning(failure: final failure?)) {
      showFailureSnackBar(context, failure);
    }
  }
}

class _RunningHost extends StatelessWidget {
  const _RunningHost({required this.state});

  final HostRunning state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HostCubit>();
    return PageBody(
      children: [
        if (state.pairingLink case final pairingLink?)
          PairingCard(pairingLink: pairingLink, onCancel: cubit.closePairing),
        ServerStatusCard(state: state, onStop: cubit.stop),
        PairedDeviceList(
          devices: state.devices,
          connectedDeviceIds: state.connectedDeviceIds,
          onRevoke: cubit.revoke,
          onPair: state.pairingLink == null ? cubit.openPairing : null,
        ),
        SecurityCard(endpoint: state.endpoint),
      ],
    );
  }
}
