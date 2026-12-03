import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/core/widgets/bottom_nav_bar.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/screens/dashboard_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/screen/profile_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/screen/settings_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_tracking_screen.dart';
import 'package:pharoh_lense/ui/home/cubit/home_state.dart';
import 'package:pharoh_lense/ui/home/cubit/home_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.viewModel, this.tabs});

  final HomeCubit? viewModel;
  final List<Widget>? tabs;

  @override
  Widget build(BuildContext context) {
    if (viewModel != null) {
      return BlocProvider<HomeCubit>.value(
        value: viewModel!,
        child: _HomeView(tabs: tabs),
      );
    }

    return BlocProvider<HomeCubit>(
      create: (_) => HomeCubit(),
      child: _HomeView(tabs: tabs),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({this.tabs});

  final List<Widget>? tabs;

  static const List<Widget> _defaultTabs = [
    DashboardScreen(),
    TripTrackingScreen(),
    ProfileScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final screenList = tabs ?? _defaultTabs;

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colors.background,
          body: IndexedStack(index: state.currentIndex, children: screenList),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.pushNamed(context, RouteName.scanner),
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            shape: const CircleBorder(),
            child: const Icon(Icons.qr_code_scanner),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomNavBar(
            currentIndex: state.currentIndex,
            onTap: (index) => context.read<HomeCubit>().selectTab(index),
          ),
        );
      },
    );
  }
}
