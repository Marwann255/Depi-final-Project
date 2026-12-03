import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/model/place.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';

class DashboardState {
  const DashboardState({
    this.userName = 'Explorer',
    this.activeTrip,
    this.recentPlaces = const [],
    this.recommendedPlaces = const [],
    this.isLoading = true,
  });

  final String userName;
  final TripModel? activeTrip;
  final List<Place> recentPlaces;
  final List<Place> recommendedPlaces;
  final bool isLoading;

  DashboardState copyWith({
    String? userName,
    TripModel? activeTrip,
    bool clearActiveTrip = false,
    List<Place>? recentPlaces,
    List<Place>? recommendedPlaces,
    bool? isLoading,
  }) {
    return DashboardState(
      userName: userName ?? this.userName,
      activeTrip: clearActiveTrip ? null : (activeTrip ?? this.activeTrip),
      recentPlaces: recentPlaces ?? this.recentPlaces,
      recommendedPlaces: recommendedPlaces ?? this.recommendedPlaces,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardState &&
        other.userName == userName &&
        other.activeTrip == activeTrip &&
        listEquals(other.recentPlaces, recentPlaces) &&
        listEquals(other.recommendedPlaces, recommendedPlaces) &&
        other.isLoading == isLoading;
  }

  @override
  int get hashCode => Object.hash(
    userName,
    activeTrip,
    Object.hashAll(recentPlaces),
    Object.hashAll(recommendedPlaces),
    isLoading,
  );
}
