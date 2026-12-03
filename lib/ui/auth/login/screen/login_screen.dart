import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/login/cubit/login_state.dart';
import 'package:pharoh_lense/ui/auth/login/cubit/login_cubit.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    this.viewModel,
    this.authRepository,
    this.profileRepository,
  });

  final LoginCubit? viewModel;
  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;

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
      return BlocProvider<LoginCubit>.value(
        value: viewModel!,
        child: const _LoginView(),
      );
    }

    return BlocProvider<LoginCubit>(
      create: (ctx) {
        final authRepo = _resolveAuth(ctx);
        final profileRepo = _resolveProfile(ctx, authRepo);
        return LoginCubit(
          authRepository: authRepo,
          profileRepository: profileRepo,
        );
      },
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.success) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteName.home,
            (route) => false,
          );
        } else if (state.status == LoginStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          context.read<LoginCubit>().clearError();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colors.background,
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/img/pharaoh mummy in Egyptian 1.png',
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.scrim.withValues(alpha: 0.35),
                      colors.scrim.withValues(alpha: 0),
                      colors.scrim,
                    ],
                    stops: const [0, 0.42, 1],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(30, 0, 30, 48),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: state.isBusy
                                  ? null
                                  : () => context
                                        .read<LoginCubit>()
                                        .signInWithGoogle(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.accentSurface,
                                foregroundColor: colors.onAccentSurface,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (state.status ==
                                      LoginStatus.submittingGoogle)
                                    SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onAccentSurface,
                                      ),
                                    )
                                  else
                                    Image.asset(
                                      'assets/img/Google.png',
                                      width: 25,
                                      height: 25,
                                    ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Continue with Google',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: state.isBusy
                                  ? null
                                  : () => context
                                        .read<LoginCubit>()
                                        .continueAsGuest(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: state.status == LoginStatus.submittingGuest
                                  ? SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : const Text(
                                      'Continue as a Guest',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
