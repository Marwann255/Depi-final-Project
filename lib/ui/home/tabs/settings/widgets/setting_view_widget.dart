import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/theme/cubit/theme_cubit.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/cubit/settings_state.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/model/setting_action_model.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/widgets/settings_section_card.dart';

class SettingViewWidget extends StatefulWidget {
  const SettingViewWidget({super.key});

  @override
  State<SettingViewWidget> createState() => _SettingViewWidgetState();
}

class _SettingViewWidgetState extends State<SettingViewWidget> {
  void _handleAction(BuildContext context, SettingActionModel action) {
    switch (action.id) {
      // case 'theme_toggle':
      //   try {
      //     context.read<ThemeCubit>().toggleTheme();
      //   } catch (_) {}
      //   break;
      case 'help_support':
        _showInfoDialog(
          context,
          title: 'Help & Support',
          message:
              'Point the scanner at any Egyptian statue or artifact to identify it, save sites in Trip Tracker, and ask the AI Tour Guide for historical context.',
        );
        break;
      case 'about':
        _showInfoDialog(
          context,
          title: 'About Pharoh Lense',
          message:
              'Pharoh Lense v1.0.0\nAI-powered Ancient Egyptian artifact recognition, trip planning, and guided museum companion.',
        );
        break;
      case 'logout':
        context.read<SettingsCubit>().signOut();
        break;
    }
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final colors = context.colors;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surfaceElevated,
        title: Text(title, style: TextStyle(color: colors.textPrimary)),
        content: Text(message, style: TextStyle(color: colors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Close', style: TextStyle(color: colors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocConsumer<SettingsCubit, SettingsState>(
          listener: (context, state) {
            if (state.signedOut) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                RouteName.login,
                (_) => false,
              );
            }
          },
          builder: (context, state) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: state.sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 20),
              itemBuilder: (_, index) => SettingsSectionCard(
                section: state.sections[index],
                onActionTap: (action) => _handleAction(context, action),
              ),
            );
          },
        ),
      ),
    );
  }
}
