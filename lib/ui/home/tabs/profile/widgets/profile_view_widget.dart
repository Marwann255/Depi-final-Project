import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/cubit/profile_state.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/widgets/profile_action_tile.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/widgets/profile_header_card.dart';

class ProfileViewWidget extends StatelessWidget {
  const ProfileViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state.signedOut) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                RouteName.login,
                (_) => false,
              );
              return;
            }
          },
          builder: (context, state) {
            final profile = state.profile;
            if (profile == null) {
              if (state.status == ProfileStatus.error) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'Could not load profile.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () =>
                              context.read<ProfileCubit>().watchProfile(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeaderCard(profile: profile),
                  const SizedBox(height: 12),
                  if (profile.isGuest) ...[
                    ProfileActionTile(
                      icon: Icons.login,
                      title: 'Connect Google Account',
                      subtitle:
                          'Sync your profile and trips across all devices',
                      onTap: state.isSaving
                          ? () {}
                          : () =>
                                context.read<ProfileCubit>().signInWithGoogle(),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ProfileActionTile(
                    icon: Icons.logout,
                    title: profile.isGuest ? 'Exit Guest Mode' : 'Sign Out',
                    subtitle: profile.isGuest
                        ? 'Return to sign-in options'
                        : 'Sign out of ${profile.email}',
                    onTap: state.isSaving
                        ? () {}
                        : () => context.read<ProfileCubit>().signOut(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
