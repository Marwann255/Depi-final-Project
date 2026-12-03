import 'package:flutter/material.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/model/setting_action_model.dart';

abstract class SettingsRepository {
  List<SettingSectionModel> getSettingsSections({required bool isDark});
}

class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository();

  @override
  List<SettingSectionModel> getSettingsSections({required bool isDark}) {
    return [
      const SettingSectionModel(
        title: 'Support & Account',
        actions: [
          SettingActionModel(
            id: 'help_support',
            title: 'Help & Support',
            subtitle: 'Get assistance or share feedback',
            icon: Icons.help_outline,
          ),
          SettingActionModel(
            id: 'about',
            title: 'About Pharoh Lense',
            subtitle: 'Version 1.0.0',
            icon: Icons.info_outline,
          ),
          SettingActionModel(
            id: 'logout',
            title: 'Log Out',
            icon: Icons.logout,
            isDestructive: true,
          ),
        ],
      ),
    ];
  }
}
