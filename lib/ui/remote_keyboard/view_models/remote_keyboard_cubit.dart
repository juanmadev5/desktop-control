import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/remote_desktop_repository.dart';
import '../../../domain/models/control_exception.dart';
import '../../../domain/models/keyboard_key.dart';
import '../../../domain/models/remote_command.dart';
import 'remote_keyboard_state.dart';

class RemoteKeyboardCubit extends Cubit<RemoteKeyboardState> {
  RemoteKeyboardCubit(this._remoteDesktop) : super(const RemoteKeyboardState());

  final RemoteDesktopRepository _remoteDesktop;

  void toggleModifier(KeyModifier modifier) {
    final heldModifiers = {...state.heldModifiers};
    if (!heldModifiers.remove(modifier)) heldModifiers.add(modifier);
    emit(RemoteKeyboardState(heldModifiers: heldModifiers));
  }

  /// Presses [key] with the held modifiers and lets go of them.
  Future<void> press(KeyboardKey key) =>
      _send(PressKeysCommand(state.heldModifiers, key));

  /// Presses the held modifiers by themselves, such as Super to open the menu.
  Future<void> pressHeldModifiers() async {
    if (state.heldModifiers.isEmpty) return;
    await _send(PressKeysCommand(state.heldModifiers));
  }

  Future<void> _send(PressKeysCommand command) async {
    if (state.heldModifiers.isNotEmpty) emit(const RemoteKeyboardState());
    try {
      await _remoteDesktop.send(command);
    } on ControlException catch (exception) {
      if (isClosed) return;
      emit(
        RemoteKeyboardState(
          heldModifiers: state.heldModifiers,
          failure: exception.code,
        ),
      );
    }
  }
}
