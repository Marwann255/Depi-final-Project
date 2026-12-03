import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/auth/login/cubit/login_state.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required AuthRepository authRepository,
    required ProfileRepository profileRepository,
  })  : _authRepository = authRepository,
        _profileRepository = profileRepository,
        super(const LoginState());

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  Future<void> signInWithGoogle() async {
    if (state.isBusy || isClosed) return;
    emit(state.copyWith(status: LoginStatus.submittingGoogle, clearError: true));

    try {
      final user = await _authRepository.signInWithGoogle();
      await _profileRepository.syncProfileFromAuth(user);
      if (isClosed) return;
      emit(state.copyWith(status: LoginStatus.success, clearError: true));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: LoginStatus.error, errorMessage: e.message));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoginStatus.error,
          errorMessage: 'Could not sign in with Google: $e',
        ),
      );
    }
  }

  Future<void> continueAsGuest() async {
    if (state.isBusy || isClosed) return;
    emit(state.copyWith(status: LoginStatus.submittingGuest, clearError: true));

    try {
      final user = await _authRepository.signInAsGuest();
      if (user != null) {
        await _profileRepository.syncProfileFromAuth(user);
      }
      if (isClosed) return;
      emit(state.copyWith(status: LoginStatus.success, clearError: true));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LoginStatus.error,
          errorMessage: 'Could not continue as guest: $e',
        ),
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null && !isClosed) {
      emit(state.copyWith(status: LoginStatus.idle, clearError: true));
    }
  }
}
