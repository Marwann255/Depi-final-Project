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
    final colors = context.colors;
    final accentColor = action.isDestructive ? colors.error : colors.primary;
    final titleColor = action.isDestructive ? colors.error : colors.textPrimary;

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
        style: context.textTheme.bodyLarge?.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: action.subtitle != null
          ? Text(
              action.subtitle!,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            )
          : null,
      trailing: Icon(Icons.chevron_right, color: accentColor),
    );
  }
}
