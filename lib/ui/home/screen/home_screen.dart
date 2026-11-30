import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/theme/app_colors.dart';
import 'package:pharoh_lense/core/widgets/bottom_nav_bar.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/screen/settings_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/screen/profile_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_tracking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bottomNavIndex = 0;

  static const List<Widget> _screens = [
    _PlaceholderTab(title: 'Home Screen'),
    TripTrackingScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkbackgroundColor,
      body: IndexedStack(index: _bottomNavIndex, children: _screens),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, RouteName.scanner),
        backgroundColor: AppColors.darkprimaryColor,
        child: const Icon(Icons.qr_code_scanner, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(
        currentIndex: _bottomNavIndex,
        onTap: (index) => setState(() => _bottomNavIndex = index),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.darkprimaryColor,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
