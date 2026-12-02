import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/model/setting_action_model.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/widgets/settings_action_tile.dart';

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.section,
    required this.onActionTap,
  });

  final SettingSectionModel section;
  final Function onActionTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            section.title,
            style: context.texttheme.titleSmall?.copyWith(
              color: context.theme.colorScheme.onSurface,
            ),
          ),
        ),
        Card(
          color: context.theme.colorScheme.primaryContainer,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (var i = 0; i < section.actions.length; i++) ...[
                SettingActionTile(
                  action: section.actions[i],
                  onTap: () => onActionTap(section.actions[i]),
                ),
                if (i < section.actions.length - 1)
                  Divider(
                    height: 1,
                    indent: 68,
                    endIndent: 16,
                    color: context.theme.colorScheme.onSurface.withValues(
                      alpha: 0.08,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
