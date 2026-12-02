import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_place_model.dart';

enum TripDetailsStatus { initial, loading, loaded, error }

class TripDetailsState {
  const TripDetailsState({
    required this.trip,
    this.status = TripDetailsStatus.initial,
    this.places = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.actionError,
  });

  final TripModel trip;
  final TripDetailsStatus status;
  final List<TripPlaceModel> places;
  final bool isSubmitting;
  final String? errorMessage;
  final String? actionError;

  int get visitedCount => places.where((p) => p.visited).length;

  double get progress {
    if (places.isEmpty) return 0;
    return visitedCount / places.length;
  }

  int get progressPercent => (progress * 100).round();

  TripDetailsState copyWith({
    TripModel? trip,
    TripDetailsStatus? status,
    List<TripPlaceModel>? places,
    bool? isSubmitting,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionError,
    bool clearActionError = false,
  }) {
    return TripDetailsState(
      trip: trip ?? this.trip,
      status: status ?? this.status,
      places: places ?? this.places,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripDetailsState &&
        other.trip == trip &&
        other.status == status &&
        listEquals(other.places, places) &&
        other.isSubmitting == isSubmitting &&
        other.errorMessage == errorMessage &&
        other.actionError == actionError;
  }

  @override
  int get hashCode => Object.hash(
    trip,
    status,
    Object.hashAll(places),
    isSubmitting,
    errorMessage,
    actionError,
  );
}
