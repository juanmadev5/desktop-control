import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/remote_desktop_repository.dart';
import '../../../domain/models/browser_action.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/remote_command.dart';
import 'remote_browser_state.dart';

class RemoteBrowserCubit extends Cubit<RemoteBrowserState> {
  RemoteBrowserCubit(this._remoteDesktop) : super(const RemoteBrowserState());

  final RemoteDesktopRepository _remoteDesktop;

  Future<void> run(BrowserAction action) async {
    try {
      await _remoteDesktop.send(ControlBrowserCommand(action));
    } on ControlException catch (exception) {
      _emitIfOpen(
        RemoteBrowserState(isOpening: state.isOpening, failure: exception.code),
      );
    }
  }

  /// Opens an address, or searches for it. Returns whether the browser got it.
  Future<bool> open(String address) async {
    if (state.isOpening) return false;
    emit(const RemoteBrowserState(isOpening: true));
    try {
      await _remoteDesktop.send(OpenInBrowserCommand(address));
      _emitIfOpen(const RemoteBrowserState());
      return true;
    } on ControlException catch (exception) {
      _emitIfOpen(RemoteBrowserState(failure: exception.code));
      return false;
    }
  }

  void _emitIfOpen(RemoteBrowserState nextState) {
    if (!isClosed) emit(nextState);
  }
}
