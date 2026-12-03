import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/repository/dashboard_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/cubit/dashboard_state.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required DashboardRepository dashboardRepository,
    required ProfileRepository profileRepository,
    required TripRepository tripRepository,
  })  : _dashboardRepository = dashboardRepository,
        _profileRepository = profileRepository,
        _tripRepository = tripRepository,
        super(const DashboardState());

  final DashboardRepository _dashboardRepository;
  final ProfileRepository _profileRepository;
  final TripRepository _tripRepository;

  StreamSubscription<UserProfileModel>? _profileSub;
  StreamSubscription<List<TripModel>>? _tripsSub;

  void load() {
    if (isClosed) return;
    emit(
      state.copyWith(
        recentPlaces: _dashboardRepository.getRecentPlaces(),
        recommendedPlaces: _dashboardRepository.getRecommendedPlaces(),
        isLoading: false,
      ),
    );

    _profileSub?.cancel();
    _profileSub = _profileRepository.watchProfile().listen(
      (profile) {
        if (!isClosed) {
          emit(state.copyWith(userName: profile.firstName));
        }
      },
      onError: (_) {},
    );

    _tripsSub?.cancel();
    _tripsSub = _tripRepository.watchTrips().listen(
      (trips) {
        if (!isClosed) {
          emit(
            state.copyWith(
              activeTrip: trips.isEmpty ? null : trips.first,
              clearActiveTrip: trips.isEmpty,
            ),
          );
        }
      },
      onError: (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    await _tripsSub?.cancel();
    return super.close();
  }
}
