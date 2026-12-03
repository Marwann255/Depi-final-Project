import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.profile});

  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasPhoto =
        profile.photoUrl != null && profile.photoUrl!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.secondary],
              ),
            ),
            child: CircleAvatar(
              backgroundColor: colors.surface,
              backgroundImage: hasPhoto
                  ? NetworkImage(profile.photoUrl!)
                  : null,
              onBackgroundImageError: hasPhoto ? (_, _) {} : null,
              child: hasPhoto
                  ? null
                  : Text(
                      profile.initials,
                      style: context.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profile.name,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            profile.email,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
