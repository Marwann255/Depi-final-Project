import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/theme/app_colors.dart';

extension BuildcontextExtension on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  AppThemeColors get colors =>
      Theme.of(this).extension<AppThemeColors>() ??
      (isDark ? AppThemeColors.dark : AppThemeColors.light);
  TextTheme get textTheme => Theme.of(this).textTheme;
  TextTheme get texttheme => Theme.of(this).textTheme;
  double get height => MediaQuery.sizeOf(this).height;
  double get width => MediaQuery.sizeOf(this).width;
}
