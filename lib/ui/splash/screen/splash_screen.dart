import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/splash/cubit/splash_state.dart';
import 'package:pharoh_lense/ui/splash/cubit/splash_cubit.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.viewModel, this.splashDelay});

  final SplashCubit? viewModel;
  final Duration? splashDelay;

  AuthRepository _resolveAuthRepo(BuildContext context) {
    try {
      return context.read<AuthRepository>();
    } catch (_) {
      return FirebaseAuthRepository();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (viewModel != null) {
      return BlocProvider<SplashCubit>.value(
        value: viewModel!,
        child: const _SplashView(),
      );
    }

    return BlocProvider<SplashCubit>(
      create: (ctx) => SplashCubit(
        authRepository: _resolveAuthRepo(ctx),
        delay: splashDelay ?? const Duration(seconds: 3),
      )..initialize(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listenWhen: (previous, current) =>
          previous.destination != current.destination &&
          current.destination != SplashDestination.none,
      listener: (context, state) {
        final route = state.destination == SplashDestination.home
            ? RouteName.home
            : RouteName.onboarding;
        Navigator.pushReplacementNamed(context, route);
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: SizedBox.expand(
          child: Image.asset(
            'assets/img/splash2.png',
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}
