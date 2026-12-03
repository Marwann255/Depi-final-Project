import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/onboarding/cubit/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(const OnboardingState());

  void completeOnboarding() {
    if (isClosed) return;
    emit(state.copyWith(completed: true));
  }
}
