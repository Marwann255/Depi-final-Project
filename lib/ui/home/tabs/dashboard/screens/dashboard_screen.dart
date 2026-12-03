import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/repository/dashboard_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/cubit/dashboard_state.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/cubit/dashboard_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/active_trip_card.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/home_header.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/recent_card.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/recommendation_card.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/section_title.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/screens/recommendation_details_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_details_screen.dart';
import 'package:pharoh_lense/ui/home/cubit/home_cubit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.viewModel,
    this.dashboardRepository,
    this.profileRepository,
    this.tripRepository,
  });

  final DashboardCubit? viewModel;
  final DashboardRepository? dashboardRepository;
  final ProfileRepository? profileRepository;
  final TripRepository? tripRepository;

  AuthRepository _resolveAuth(BuildContext context) {
    try {
      return context.read<AuthRepository>();
    } catch (_) {
      return FirebaseAuthRepository();
    }
  }

  DashboardRepository _resolveDashboard(BuildContext context) {
    if (dashboardRepository != null) return dashboardRepository!;
    try {
      return context.read<DashboardRepository>();
    } catch (_) {
      return const LocalDashboardRepository();
    }
  }

  ProfileRepository _resolveProfile(BuildContext context) {
    if (profileRepository != null) return profileRepository!;
    try {
      return context.read<ProfileRepository>();
    } catch (_) {
      return FirestoreProfileRepository(authRepository: _resolveAuth(context));
    }
  }

  TripRepository _resolveTrips(BuildContext context) {
    if (tripRepository != null) return tripRepository!;
    try {
      return context.read<TripRepository>();
    } catch (_) {
      return FirestoreTripRepository(authRepository: _resolveAuth(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTrips = _resolveTrips(context);

    if (viewModel != null) {
      return BlocProvider<DashboardCubit>.value(
        value: viewModel!,
        child: _DashboardView(tripRepository: resolvedTrips),
      );
    }

    return BlocProvider<DashboardCubit>(
      create: (ctx) => DashboardCubit(
        dashboardRepository: _resolveDashboard(ctx),
        profileRepository: _resolveProfile(ctx),
        tripRepository: resolvedTrips,
      )..load(),
      child: _DashboardView(tripRepository: resolvedTrips),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.tripRepository});

  final TripRepository tripRepository;

  void _openTripsTab(BuildContext context) {
    try {
      context.read<HomeCubit>().selectTab(1);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(userName: state.userName, onExploreTap: () {}),
                const SizedBox(height: 16),
                ActiveTripCard(
                  trip: state.activeTrip,
                  onTap: () {
                    final trip = state.activeTrip;
                    if (trip != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TripDetailsScreen(
                            trip: trip,
                            repository: tripRepository,
                          ),
                        ),
                      );
                    } else {
                      _openTripsTab(context);
                    }
                  },
                ),
                const SizedBox(height: 16),
                SectionTitle(
                  title: 'Recommendations',
                  onTitlePressed: () {},
                  onViewAllPressed: () {},
                ),
                const SizedBox(height: 12),
                ...state.recommendedPlaces.map(
                  (place) => Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                    child: RecommendationCard(
                      place: place,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              RecommendationDetailsScreen(place: place),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
