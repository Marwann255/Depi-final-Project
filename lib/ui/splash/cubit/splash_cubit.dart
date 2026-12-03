import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/splash/cubit/splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required AuthRepository authRepository,
    this.delay = const Duration(seconds: 3),
  })  : _authRepository = authRepository,
        super(const SplashState());

  final AuthRepository _authRepository;
  final Duration delay;

  Future<void> initialize() async {
    if (isClosed) return;
    emit(state.copyWith(status: SplashStatus.loading));
    await Future<void>.delayed(delay);
    if (isClosed) return;

    final hasUser = _authRepository.currentUser != null;
    emit(
      state.copyWith(
        status: SplashStatus.ready,
        destination:
            hasUser ? SplashDestination.home : SplashDestination.onboarding,
      ),
    );
  }
}
