import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';

enum TripsStatus { initial, loading, loaded, error }

class TripsState {
  const TripsState({
    this.status = TripsStatus.initial,
    this.trips = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.actionError,
  });

  final TripsStatus status;
  final List<TripModel> trips;
  final bool isSubmitting;
  final String? errorMessage;
  final String? actionError;

  TripsState copyWith({
    TripsStatus? status,
    List<TripModel>? trips,
    bool? isSubmitting,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionError,
    bool clearActionError = false,
  }) {
    return TripsState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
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
    return other is TripsState &&
        other.status == status &&
        listEquals(other.trips, trips) &&
        other.isSubmitting == isSubmitting &&
        other.errorMessage == errorMessage &&
        other.actionError == actionError;
  }

  @override
  int get hashCode => Object.hash(
    status,
    Object.hashAll(trips),
    isSubmitting,
    errorMessage,
    actionError,
  );
}
