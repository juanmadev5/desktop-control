import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/pointer_preferences_repository.dart';
import '../../../domain/models/control_exception.dart';
import 'pointer_settings_state.dart';

class PointerSettingsCubit extends Cubit<PointerSettingsState> {
  PointerSettingsCubit(this._repository)
    : super(PointerSettingsState(_repository.preferences));

  final PointerPreferencesRepository _repository;

  void setSensitivity(int sensitivity) => emit(
    PointerSettingsState(state.preferences.copyWith(sensitivity: sensitivity)),
  );

  void setAcceleration(int acceleration) => emit(
    PointerSettingsState(
      state.preferences.copyWith(acceleration: acceleration),
    ),
  );

  Future<void> save() async {
    final preferences = state.preferences;
    try {
      await _repository.save(preferences);
    } on ControlException catch (exception) {
      if (isClosed) return;
      emit(PointerSettingsState(preferences, failure: exception.code));
    }
  }
}
