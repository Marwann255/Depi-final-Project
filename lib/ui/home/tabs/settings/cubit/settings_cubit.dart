import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required SettingsRepository settingsRepository,
    required AuthRepository authRepository,
  })  : _settingsRepository = settingsRepository,
        _authRepository = authRepository,
        super(const SettingsState());

  final SettingsRepository _settingsRepository;
  final AuthRepository _authRepository;

  void loadSettings({required bool isDark}) {
    if (isClosed) return;
    emit(
      state.copyWith(status: SettingsStatus.loading, clearErrorMessage: true),
    );

    try {
      final sections = _settingsRepository.getSettingsSections(isDark: isDark);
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

  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      if (!isClosed) {
        emit(state.copyWith(signedOut: true));
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SettingsStatus.error,
            errorMessage: 'Could not log out: $e',
          ),
        );
      }
    }
  }
}
