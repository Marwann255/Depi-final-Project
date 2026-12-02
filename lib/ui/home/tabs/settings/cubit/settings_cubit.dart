import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_state.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;

  void loadSettings() {
    if (isClosed) return;
    emit(
      state.copyWith(status: SettingsStatus.loading, clearErrorMessage: true),
    );

    try {
      final sections = _repository.getSettingsSections();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SettingsStatus.loaded,
          sections: sections,
          clearErrorMessage: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: 'Could not load menu actions.',
        ),
      );
    }
  }
}
