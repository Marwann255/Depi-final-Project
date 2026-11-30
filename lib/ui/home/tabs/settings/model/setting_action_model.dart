import 'package:flutter/material.dart';

class SettingActionModel {
  const SettingActionModel({
    required this.id,
    required this.title,
    required this.icon,
    this.subtitle,
    this.isDestructive = false,
    this.onTap,
  });

  final String id;
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingActionModel &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.icon == icon &&
        other.isDestructive == isDestructive;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, icon, isDestructive);
}

class SettingSectionModel {
  const SettingSectionModel({required this.title, required this.actions});

  final String title;
  final List<SettingActionModel> actions;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SettingSectionModel || other.title != title) return false;
    if (other.actions.length != actions.length) return false;
    for (var i = 0; i < actions.length; i++) {
      if (other.actions[i] != actions[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(title, Object.hashAll(actions));
}
