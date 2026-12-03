import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Dark Theme Palette
  static const Color darkBackgroundColor = Color(0xff161310);
  static const Color darkSurfaceColor = Color(0xff282420);
  static const Color darkElevatedColor = Color(0xff241F1D);
  static const Color darkPrimaryColor = Color(0xffd4af37);
  static const Color darkSecondaryColor = Color(0xff6e5b1d);
  static const Color darkTextColor = Color(0xffEFE8DA);

  // Light Theme Palette
  static const Color lightBackgroundColor = Color(0xffFFF8F5);
  static const Color lightSurfaceColor = Color(0xffF1E8E2);
  static const Color lightElevatedColor = Color(0xffFAF3EE);
  static const Color lightPrimaryColor = Color(0xffB88E14);
  static const Color lightSecondaryColor = Color(0xff8A6A12);
  static const Color lightTextColor = Color(0xff1E1915);

  // Shared Semantic Colors
  static const Color greenColor = Color(0xFF6DBE45);
  static const Color goldBright = Color(0xFFD2A927);
  static const Color accentChipBg = Color(0xFFF3E7B8);
  static const Color accentSurfaceBg = Color(0xFFF1EBDD);
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.primary,
    required this.secondary,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentChip,
    required this.onAccentChip,
    required this.accentSurface,
    required this.onAccentSurface,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.border,
    required this.divider,
    required this.scrim,
    required this.overlayText,
    required this.overlayTextSecondary,
    required this.headerGradientStart,
    required this.headerGradientEnd,
    required this.goldGradientStart,
    required this.goldGradientEnd,
    required this.navBarBackground,
    required this.navBarActive,
    required this.navBarInactive,
    required this.progressTrack,
    required this.imageFallback,
  });

  final Color background;
  final Color surface;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color primary;
  final Color secondary;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accentChip;
  final Color onAccentChip;
  final Color accentSurface;
  final Color onAccentSurface;
  final Color success;
  final Color warning;
  final Color error;
  final Color onError;
  final Color border;
  final Color divider;
  final Color scrim;
  final Color overlayText;
  final Color overlayTextSecondary;
  final Color headerGradientStart;
  final Color headerGradientEnd;
  final Color goldGradientStart;
  final Color goldGradientEnd;
  final Color navBarBackground;
  final Color navBarActive;
  final Color navBarInactive;
  final Color progressTrack;
  final Color imageFallback;

  static const AppThemeColors dark = AppThemeColors(
    background: AppColors.darkBackgroundColor,
    surface: AppColors.darkBackgroundColor,
    surfaceCard: AppColors.darkSurfaceColor,
    surfaceElevated: AppColors.darkElevatedColor,
    primary: AppColors.darkPrimaryColor,
    secondary: AppColors.darkSecondaryColor,
    onPrimary: Color(0xFF161310),
    textPrimary: AppColors.darkTextColor,
    textSecondary: Color(0xB3EFE8DA),
    textMuted: Color(0x8AEFE8DA),
    accentChip: AppColors.accentChipBg,
    onAccentChip: Color(0xFF1E1915),
    accentSurface: AppColors.accentSurfaceBg,
    onAccentSurface: Color(0xFF161310),
    success: AppColors.greenColor,
    warning: Color(0xFFFFAB40),
    error: Color(0xFFEF5350),
    onError: Color(0xFFFFFFFF),
    border: Color(0x40D4AF37),
    divider: Color(0x1AEFE8DA),
    scrim: Color(0x99000000),
    overlayText: Color(0xFFFFFFFF),
    overlayTextSecondary: Color(0xB3FFFFFF),
    headerGradientStart: Color(0xFF8A7518),
    headerGradientEnd: Color(0xFFC9A227),
    goldGradientStart: Color(0xFF6E5B1D),
    goldGradientEnd: Color(0xFFD4AF37),
    navBarBackground: AppColors.darkSurfaceColor,
    navBarActive: AppColors.darkPrimaryColor,
    navBarInactive: Color(0x99EFE8DA),
    progressTrack: Color(0xFF1E1A18),
    imageFallback: Color(0xFF3A3127),
  );

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.lightBackgroundColor,
    surface: AppColors.lightBackgroundColor,
    surfaceCard: AppColors.lightSurfaceColor,
    surfaceElevated: AppColors.lightElevatedColor,
    primary: AppColors.lightPrimaryColor,
    secondary: AppColors.lightSecondaryColor,
    onPrimary: Color(0xFF161310),
    textPrimary: AppColors.lightTextColor,
    textSecondary: Color(0xB31E1915),
    textMuted: Color(0x8A1E1915),
    accentChip: AppColors.accentChipBg,
    onAccentChip: Color(0xFF1E1915),
    accentSurface: AppColors.accentSurfaceBg,
    onAccentSurface: Color(0xFF161310),
    success: Color(0xFF4F9D2D),
    warning: Color(0xFFE65100),
    error: Color(0xFFD32F2F),
    onError: Color(0xFFFFFFFF),
    border: Color(0x4DB88E14),
    divider: Color(0x1A1E1915),
    scrim: Color(0x8A000000),
    overlayText: Color(0xFFFFFFFF),
    overlayTextSecondary: Color(0xD9FFFFFF),
    headerGradientStart: Color(0xFF9C8A1E),
    headerGradientEnd: Color(0xFFD9BE4A),
    goldGradientStart: Color(0xFF8A6A12),
    goldGradientEnd: Color(0xFFD2A927),
    navBarBackground: AppColors.lightSurfaceColor,
    navBarActive: AppColors.lightPrimaryColor,
    navBarInactive: Color(0x991E1915),
    progressTrack: Color(0xFFE0D4C8),
    imageFallback: Color(0xFFD9B26A),
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? primary,
    Color? secondary,
    Color? onPrimary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accentChip,
    Color? onAccentChip,
    Color? accentSurface,
    Color? onAccentSurface,
    Color? success,
    Color? warning,
    Color? error,
    Color? onError,
    Color? border,
    Color? divider,
    Color? scrim,
    Color? overlayText,
    Color? overlayTextSecondary,
    Color? headerGradientStart,
    Color? headerGradientEnd,
    Color? goldGradientStart,
    Color? goldGradientEnd,
    Color? navBarBackground,
    Color? navBarActive,
    Color? navBarInactive,
    Color? progressTrack,
    Color? imageFallback,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      onPrimary: onPrimary ?? this.onPrimary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accentChip: accentChip ?? this.accentChip,
      onAccentChip: onAccentChip ?? this.onAccentChip,
      accentSurface: accentSurface ?? this.accentSurface,
      onAccentSurface: onAccentSurface ?? this.onAccentSurface,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      scrim: scrim ?? this.scrim,
      overlayText: overlayText ?? this.overlayText,
      overlayTextSecondary: overlayTextSecondary ?? this.overlayTextSecondary,
      headerGradientStart: headerGradientStart ?? this.headerGradientStart,
      headerGradientEnd: headerGradientEnd ?? this.headerGradientEnd,
      goldGradientStart: goldGradientStart ?? this.goldGradientStart,
      goldGradientEnd: goldGradientEnd ?? this.goldGradientEnd,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navBarActive: navBarActive ?? this.navBarActive,
      navBarInactive: navBarInactive ?? this.navBarInactive,
      progressTrack: progressTrack ?? this.progressTrack,
      imageFallback: imageFallback ?? this.imageFallback,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accentChip: Color.lerp(accentChip, other.accentChip, t)!,
      onAccentChip: Color.lerp(onAccentChip, other.onAccentChip, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      onAccentSurface: Color.lerp(onAccentSurface, other.onAccentSurface, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      overlayText: Color.lerp(overlayText, other.overlayText, t)!,
      overlayTextSecondary:
          Color.lerp(overlayTextSecondary, other.overlayTextSecondary, t)!,
      headerGradientStart:
          Color.lerp(headerGradientStart, other.headerGradientStart, t)!,
      headerGradientEnd:
          Color.lerp(headerGradientEnd, other.headerGradientEnd, t)!,
      goldGradientStart:
          Color.lerp(goldGradientStart, other.goldGradientStart, t)!,
      goldGradientEnd: Color.lerp(goldGradientEnd, other.goldGradientEnd, t)!,
      navBarBackground:
          Color.lerp(navBarBackground, other.navBarBackground, t)!,
      navBarActive: Color.lerp(navBarActive, other.navBarActive, t)!,
      navBarInactive: Color.lerp(navBarInactive, other.navBarInactive, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      imageFallback: Color.lerp(imageFallback, other.imageFallback, t)!,
    );
  }
}
