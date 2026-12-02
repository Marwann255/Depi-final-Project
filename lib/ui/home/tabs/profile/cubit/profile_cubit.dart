import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_state.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> loadProfile() async {
    if (isClosed) return;
    emit(
      state.copyWith(status: ProfileStatus.loading, clearErrorMessage: true),
    );

    try {
      final profile = await _repository.getProfile();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.loaded,
          profile: profile,
          clearErrorMessage: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: 'Could not load profile.',
        ),
      );
    }
  }
}
