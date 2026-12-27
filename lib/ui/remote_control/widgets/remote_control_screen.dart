import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/volume_state.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../core/error_messages.dart';
import '../../core/failure_snack_bar.dart';
import '../../core/page_body.dart';
import '../../core/status_view.dart';
import '../../remote_browser/widgets/browser_view.dart';
import '../../remote_keyboard/widgets/keyboard_view.dart';
import '../../remote_pointer/widgets/pointer_view.dart';
import '../view_models/remote_control_cubit.dart';
import '../view_models/remote_control_state.dart';
import 'playback_card.dart';
import 'volume_card.dart';

enum _RemoteMode { mouse, keyboard, browser, media }

class RemoteControlScreen extends StatefulWidget {
  const RemoteControlScreen({super.key});

  @override
  State<RemoteControlScreen> createState() => _RemoteControlScreenState();
}

class _RemoteControlScreenState extends State<RemoteControlScreen> {
  late final AppLifecycleListener _lifecycleListener;
  _RemoteMode _selectedMode = _RemoteMode.mouse;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: context.read<RemoteControlCubit>().resume,
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<RemoteControlCubit, RemoteControlState>(
        listener: _reactTo,
        buildWhen: _changesScreen,
        builder: (context, state) {
          final localizations = AppLocalizations.of(context);
          final cubit = context.read<RemoteControlCubit>();
          final isLandscape =
              MediaQuery.orientationOf(context) == Orientation.landscape;
          return Scaffold(
            appBar: AppBar(
              title: Text(switch (state) {
                RemoteControlConnected(:final hostName) => hostName,
                _ => localizations.appTitle,
              }),
              actions: [
                IconButton(
                  tooltip: localizations.openSettings,
                  icon: const Icon(Icons.settings),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
            body: switch (state) {
              RemoteControlConnecting() || RemoteControlUnpaired() =>
                ProgressStatusView(message: localizations.connecting),
              RemoteControlDisconnected(:final code) => ErrorStatusView(
                message: localizations.messageFor(code),
                onRetry: cubit.connect,
              ),
              RemoteControlConnected() => Row(
                children: [
                  if (isLandscape)
                    _ModeRail(
                      selectedMode: _selectedMode,
                      onSelected: _selectMode,
                    ),
                  // The key keeps a half-written text when the phone rotates.
                  Expanded(
                    key: const ValueKey(_ConnectedModes),
                    // The scaffold already took its share of the padding, so
                    // it has to be read from inside the body.
                    child: Builder(
                      builder: (context) => MediaQuery.removePadding(
                        context: context,
                        removeLeft: isLandscape,
                        child: _ConnectedModes(selectedMode: _selectedMode),
                      ),
                    ),
                  ),
                ],
              ),
            },
            bottomNavigationBar: _buildModeBar(state, isLandscape: isLandscape),
          );
        },
      );

  /// Null in landscape, where the rail takes its place.
  Widget? _buildModeBar(RemoteControlState state, {required bool isLandscape}) {
    if (isLandscape || state is! RemoteControlConnected) return null;
    return _ModeBar(selectedMode: _selectedMode, onSelected: _selectMode);
  }

  /// Volume and text changes only redraw their own card: redrawing every mode
  /// while a slider moves makes it stutter.
  bool _changesScreen(RemoteControlState previous, RemoteControlState current) {
    if (previous is! RemoteControlConnected) return true;
    if (current is! RemoteControlConnected) return true;
    return previous.hostName != current.hostName;
  }

  void _selectMode(_RemoteMode mode) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selectedMode = mode);
  }

  void _reactTo(BuildContext context, RemoteControlState state) {
    if (state is RemoteControlUnpaired) {
      context.go(AppRoutes.pairing);
      return;
    }
    if (state case RemoteControlConnected(failure: final failure?)) {
      showFailureSnackBar(context, failure);
    }
  }
}

extension on _RemoteMode {
  IconData get icon => switch (this) {
    _RemoteMode.mouse => Icons.mouse,
    _RemoteMode.keyboard => Icons.keyboard,
    _RemoteMode.browser => Icons.public,
    _RemoteMode.media => Icons.play_circle_outline,
  };

  String labelIn(AppLocalizations localizations) => switch (this) {
    _RemoteMode.mouse => localizations.mouse,
    _RemoteMode.keyboard => localizations.keyboard,
    _RemoteMode.browser => localizations.browser,
    _RemoteMode.media => localizations.media,
  };
}

class _ModeBar extends StatelessWidget {
  const _ModeBar({required this.selectedMode, required this.onSelected});

  final _RemoteMode selectedMode;
  final ValueChanged<_RemoteMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return NavigationBar(
      selectedIndex: _RemoteMode.values.indexOf(selectedMode),
      onDestinationSelected: (index) => onSelected(_RemoteMode.values[index]),
      destinations: [
        for (final mode in _RemoteMode.values)
          NavigationDestination(
            icon: Icon(mode.icon),
            label: mode.labelIn(localizations),
          ),
      ],
    );
  }
}

/// Used in landscape, where a bottom bar would take the little height there is.
class _ModeRail extends StatelessWidget {
  const _ModeRail({required this.selectedMode, required this.onSelected});

  final _RemoteMode selectedMode;
  final ValueChanged<_RemoteMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return NavigationRail(
      labelType: NavigationRailLabelType.all,
      selectedIndex: _RemoteMode.values.indexOf(selectedMode),
      onDestinationSelected: (index) => onSelected(_RemoteMode.values[index]),
      destinations: [
        for (final mode in _RemoteMode.values)
          NavigationRailDestination(
            icon: Icon(mode.icon),
            label: Text(mode.labelIn(localizations)),
          ),
      ],
    );
  }
}

/// Keeps every mode alive so that switching does not lose a half-written text.
class _ConnectedModes extends StatelessWidget {
  const _ConnectedModes({required this.selectedMode});

  final _RemoteMode selectedMode;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RemoteControlCubit>();
    return IndexedStack(
      index: _RemoteMode.values.indexOf(selectedMode),
      sizing: StackFit.expand,
      children: [
        for (final mode in _RemoteMode.values)
          switch (mode) {
            _RemoteMode.mouse => const PointerView(),
            _RemoteMode.keyboard =>
              BlocSelector<RemoteControlCubit, RemoteControlState, bool>(
                selector: (state) =>
                    state is RemoteControlConnected && state.isSendingText,
                builder: (_, isSendingText) => KeyboardView(
                  isSendingText: isSendingText,
                  onSendText: cubit.sendText,
                ),
              ),
            _RemoteMode.browser => const BrowserView(),
            _RemoteMode.media => PageBody(
              children: [
                PlaybackCard(
                  onMediaKeyPressed: cubit.pressMediaKey,
                  onVideoAction: cubit.controlVideo,
                  onSiteOpened: cubit.openVideoSite,
                ),
                BlocSelector<
                  RemoteControlCubit,
                  RemoteControlState,
                  VolumeState?
                >(
                  selector: (state) => switch (state) {
                    RemoteControlConnected(:final volume) => volume,
                    _ => null,
                  },
                  builder: (_, volume) => VolumeCard(
                    volume: volume,
                    onLevelChanged: cubit.setLevel,
                    onLevelStepped: cubit.stepLevel,
                    onMutedChanged: (isMuted) =>
                        cubit.setMuted(isMuted: isMuted),
                  ),
                ),
              ],
            ),
          },
      ],
    );
  }
}
