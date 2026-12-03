import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/widgets/profile_view_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.profileRepository,
    this.authRepository,
    this.viewModel,
  });

  final ProfileRepository? profileRepository;
  final AuthRepository? authRepository;
  final ProfileCubit? viewModel;

  AuthRepository _resolveAuth(BuildContext context) {
    if (authRepository != null) return authRepository!;
    try {
      return context.read<AuthRepository>();
    } catch (_) {
      return FirebaseAuthRepository();
    }
  }

  ProfileRepository _resolveProfile(
    BuildContext context,
    AuthRepository authRepo,
  ) {
    if (profileRepository != null) return profileRepository!;
    try {
      return context.read<ProfileRepository>();
    } catch (_) {
      return FirestoreProfileRepository(authRepository: authRepo);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (viewModel != null) {
      return BlocProvider<ProfileCubit>.value(
        value: viewModel!,
        child: const ProfileViewWidget(),
      );
    }

    return BlocProvider<ProfileCubit>(
      create: (ctx) {
        final authRepo = _resolveAuth(ctx);
        final profileRepo = _resolveProfile(ctx, authRepo);
        return ProfileCubit(
          profileRepository: profileRepo,
          authRepository: authRepo,
        )..watchProfile();
      },
      child: const ProfileViewWidget(),
    );
  }
}
