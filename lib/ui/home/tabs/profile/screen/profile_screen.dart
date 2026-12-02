import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_state.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/widgets/profile_header_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.repository, this.cubit});

  final ProfileRepository? repository;
  final ProfileCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? const LocalProfileRepository();

    if (cubit != null) {
      return BlocProvider.value(value: cubit!, child: const _ProfileView());
    }

    return BlocProvider(
      create: (_) => ProfileCubit(repo)..loadProfile(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: context.theme.colorScheme.surface,
        foregroundColor: context.theme.colorScheme.onSurface,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state.status == ProfileStatus.initial ||
                state.status == ProfileStatus.loading) {
              return Center(
                child: CircularProgressIndicator(
                  color: context.theme.colorScheme.primary,
                ),
              );
            }

            if (state.status == ProfileStatus.error || state.profile == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person_off_outlined,
                        size: 56,
                        color: context.theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage ?? 'Could not load profile.',
                        style: context.texttheme.bodyLarge?.copyWith(
                          color: context.theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () =>
                            context.read<ProfileCubit>().loadProfile(),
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

            final profile = state.profile!;

            return Column(
              children: [
                Center(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * .25,
                    width: MediaQuery.of(context).size.width * .9,
                    child: ProfileHeaderCard(profile: profile),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
