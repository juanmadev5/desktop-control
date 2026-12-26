import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/tray_menu.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../view_models/host_cubit.dart';
import '../view_models/host_state.dart';

/// Keeps the menu of the system tray in step with the server and the language.
class HostTrayMenu extends StatefulWidget {
  const HostTrayMenu({required this.child, super.key});

  final Widget child;

  @override
  State<HostTrayMenu> createState() => _HostTrayMenuState();
}

class _HostTrayMenuState extends State<HostTrayMenu> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update(context.read<HostCubit>().state);
  }

  @override
  Widget build(BuildContext context) => BlocListener<HostCubit, HostState>(
    listenWhen: (previous, current) =>
        previous.runtimeType != current.runtimeType,
    listener: (_, state) => _update(state),
    child: widget.child,
  );

  void _update(HostState state) {
    final localizations = AppLocalizations.of(context);
    final isServing = switch (state) {
      HostStarting() || HostRunning() => true,
      HostStopped() || HostUnavailable() => false,
    };
    final status = isServing
        ? localizations.serverRunning
        : localizations.serverStopped;
    unawaited(
      context.read<HostCubit>().updateTray(
        TrayMenu(
          tooltip: '${localizations.appTitle}: $status',
          openLabel: localizations.openApp,
          toggleServerLabel: isServing
              ? localizations.stopServer
              : localizations.startServer,
          quitLabel: localizations.quitApp,
        ),
      ),
    );
  }
}
