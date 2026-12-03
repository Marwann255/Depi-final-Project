import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required ProfileRepository profileRepository,
    required AuthRepository authRepository,
  })  : _profileRepository = profileRepository,
        _authRepository = authRepository,
        super(const ProfileState());

  final ProfileRepository _profileRepository;
  final AuthRepository _authRepository;
  StreamSubscription<UserProfileModel>? _profileSub;

  void watchProfile() {
    _profileSub?.cancel();
    if (!isClosed) {
      emit(
        state.copyWith(status: ProfileStatus.loading, clearErrorMessage: true),
      );
    }

    _profileSub = _profileRepository.watchProfile().listen(
      (profile) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ProfileStatus.loaded,
            profile: profile,
            clearErrorMessage: true,
          ),
        );
      },
      onError: (Object error) {
        debugPrint('Profile watch error: $error');
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: 'Could not load profile.',
          ),
        );
      },
    );
  }

  Future<void> loadProfile() async {
    if (isClosed) return;
    emit(
      state.copyWith(status: ProfileStatus.loading, clearErrorMessage: true),
    );

    try {
      final profile = await _profileRepository.getProfile();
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

  Future<bool> updateProfile({
    required String name,
    String? bio,
    String? favoriteEra,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || state.isSaving || isClosed) return false;

    emit(state.copyWith(isSaving: true, clearActionMessage: true));
    try {
      final updated = await _profileRepository.updateProfile(
        name: trimmed,
        bio: bio,
        favoriteEra: favoriteEra,
      );
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: ProfileStatus.loaded,
          profile: updated,
          isSaving: false,
          actionMessage: 'Profile updated successfully.',
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Update profile error: $e');
      if (isClosed) return false;
      emit(
        state.copyWith(
          isSaving: false,
          actionMessage: 'Could not update profile: $e',
        ),
      );
      return false;
    }
  }

  Future<void> signInWithGoogle() async {
    if (state.isSaving || isClosed) return;
    emit(state.copyWith(isSaving: true, clearActionMessage: true));
    try {
      final user = await _authRepository.signInWithGoogle();
      final synced = await _profileRepository.syncProfileFromAuth(user);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.loaded,
          profile: synced,
          isSaving: false,
          actionMessage: 'Signed in as ${synced.name}.',
        ),
      );
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, actionMessage: e.message));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          actionMessage: 'Could not connect Google account: $e',
        ),
      );
    }
  }

  Future<void> signOut() async {
    if (state.isSaving || isClosed) return;
    emit(state.copyWith(isSaving: true, clearActionMessage: true));
    try {
      await _authRepository.signOut();
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, signedOut: true));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isSaving: false,
          actionMessage: 'Could not sign out: $e',
        ),
      );
    }
  }

  void clearActionMessage() {
    if (state.actionMessage != null && !isClosed) {
      emit(state.copyWith(clearActionMessage: true));
    }
  }

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    return super.close();
  }
}
