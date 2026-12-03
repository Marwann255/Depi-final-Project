import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/widgets/setting_view_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.repository,
    this.authRepository,
    this.viewModel,
  });

  final SettingsRepository? repository;
  final AuthRepository? authRepository;
  final SettingsCubit? viewModel;

  SettingsRepository _resolveSettings(BuildContext context) {
    if (repository != null) return repository!;
    try {
      return context.read<SettingsRepository>();
    } catch (_) {
      return const LocalSettingsRepository();
    }
  }

  AuthRepository _resolveAuth(BuildContext context) {
    if (authRepository != null) return authRepository!;
    try {
      return context.read<AuthRepository>();
    } catch (_) {
      return FirebaseAuthRepository();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (viewModel != null) {
      return BlocProvider<SettingsCubit>.value(
        value: viewModel!,
        child: const SettingViewWidget(),
      );
    }

    final isDark = context.isDark;
    return BlocProvider<SettingsCubit>(
      create: (ctx) => SettingsCubit(
        settingsRepository: _resolveSettings(ctx),
        authRepository: _resolveAuth(ctx),
      )..loadSettings(isDark: isDark),
      child: const SettingViewWidget(),
    );
  }
}
