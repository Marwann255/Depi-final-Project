import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_state.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/repository/settings_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/widgets/settings_section_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.repository, this.cubit});

  final SettingsRepository? repository;
  final SettingsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? const LocalSettingsRepository();

    if (cubit != null) {
      return BlocProvider.value(value: cubit!, child: const _MenuView());
    }

    return BlocProvider(
      create: (_) => SettingsCubit(repo)..loadSettings(),
      child: const _MenuView(),
    );
  }
}

class _MenuView extends StatelessWidget {
  const _MenuView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.theme.colorScheme.surface,
        foregroundColor: context.theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            if (state.status == SettingsStatus.initial ||
                state.status == SettingsStatus.loading) {
              return Center(
                child: CircularProgressIndicator(
                  color: context.theme.colorScheme.primary,
                ),
              );
            }

            if (state.status == SettingsStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.menu_open,
                        size: 56,
                        color: context.theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'Could not load menu.',
                        style: context.texttheme.bodyLarge?.copyWith(
                          color: context.theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () =>
                            context.read<SettingsCubit>().loadSettings(),
                        child: Text(
                          'Retry',
                          style: context.texttheme.bodyLarge?.copyWith(
                            color: context.theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: state.sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 20),
              itemBuilder: (_, index) => SettingsSectionCard(
                section: state.sections[index],
                onActionTap: () {},
              ),
            );
          },
        ),
      ),
    );
  }
}
