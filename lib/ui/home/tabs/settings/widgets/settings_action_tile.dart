import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/model/setting_action_model.dart';

class SettingActionTile extends StatelessWidget {
  const SettingActionTile({
    super.key,
    required this.action,
    required this.onTap,
  });

  final SettingActionModel action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = action.isDestructive
        ? context.theme.colorScheme.error
        : context.theme.colorScheme.primary;
    final titleColor = action.isDestructive
        ? context.theme.colorScheme.error
        : context.theme.colorScheme.onSurface;

    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(action.icon, color: accentColor, size: 22),
      ),
      title: Text(
        action.title,
        style: context.texttheme.bodyLarge?.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: action.subtitle != null
          ? Text(
              action.subtitle!,
              style: context.texttheme.bodySmall?.copyWith(
                color: context.theme.colorScheme.onSurface.withValues(
                  alpha: 0.65,
                ),
              ),
            )
          : null,
      trailing: Icon(Icons.chevron_right, color: accentColor),
    );
  }
}
