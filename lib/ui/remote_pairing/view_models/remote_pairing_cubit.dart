import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/paired_host_repository.dart';
import '../../../domain/models/control_exception.dart';
import 'remote_pairing_state.dart';

class RemotePairingCubit extends Cubit<RemotePairingState> {
  RemotePairingCubit(this._pairedHosts) : super(const RemotePairingIdle());

  final PairedHostRepository _pairedHosts;

  Future<void> pair(String pairingLink) async {
    final isBusy =
        state is RemotePairingInProgress || state is RemotePairingCompleted;
    if (isBusy) return;
    emit(const RemotePairingInProgress());
    try {
      await _pairedHosts.pair(pairingLink);
      _emitIfOpen(const RemotePairingCompleted());
    } on ControlException catch (exception) {
      _emitIfOpen(RemotePairingFailed(exception.code));
    }
  }

  void restart() => emit(const RemotePairingIdle());

  void _emitIfOpen(RemotePairingState nextState) {
    if (!isClosed) emit(nextState);
  }
}
