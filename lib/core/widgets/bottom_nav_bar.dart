import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<IconData> _icons = [
    Icons.home,
    Icons.route_outlined,
    Icons.person,
    Icons.menu,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedBottomNavigationBar(
      activeColor: colors.navBarActive,
      inactiveColor: colors.navBarInactive,
      backgroundColor: colors.navBarBackground,
      icons: _icons,
      iconSize: 28,
      activeIndex: currentIndex,
      gapLocation: GapLocation.center,
      notchSmoothness: NotchSmoothness.defaultEdge,
      onTap: onTap,
    );
  }
}
