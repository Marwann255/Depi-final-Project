import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/ui/auth/login/screen/login_screen.dart';
import 'package:pharoh_lense/ui/home/screen/home_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/screen/profile_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/screen/chatbot_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/screen/device_camera_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/screen/info_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/screen/settings_screen.dart';
import 'package:pharoh_lense/ui/onboarding/screen/onboarding_screen.dart';
import 'package:pharoh_lense/ui/splash/screen/splash_screen.dart';

abstract class AppRoutes {
  static Map<String, Widget Function(BuildContext)> routes = {
    RouteName.splash: (_) => const SplashScreen(),
    RouteName.onboarding: (_) => const OnboardingScreen(),
    RouteName.login: (_) => const LoginScreen(),
    RouteName.home: (_) => const HomeScreen(),
    RouteName.chatbot: (_) => const ChatbotScreen(),
    RouteName.scanner: (_) => const ScannerScreen(),
    RouteName.info: (_) => const InfoScreen(),
    RouteName.profile: (_) => const ProfileScreen(),
    RouteName.menu: (_) => const SettingsScreen(),
  };
}
