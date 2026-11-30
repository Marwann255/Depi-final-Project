import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trips_state.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';

class TripsCubit extends Cubit<TripsState> {
  TripsCubit(this._repository) : super(const TripsState());

  final TripRepository _repository;
  StreamSubscription<List<TripModel>>? _tripsSubscription;

  void watchTrips() {
    _tripsSubscription?.cancel();
    if (!isClosed) {
      emit(state.copyWith(status: TripsStatus.loading, clearErrorMessage: true));
    }

    _tripsSubscription = _repository.watchTrips().listen(
      (trips) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: TripsStatus.loaded,
            trips: trips,
            clearErrorMessage: true,
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Trips stream error: $error');
        if (isClosed) return;
        emit(
          state.copyWith(
            status: TripsStatus.error,
            errorMessage: formatTripError(
              error,
              fallback: 'Failed to load trips',
            ),
          ),
        );
      },
    );
  }

  Future<TripModel?> createTrip(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty || state.isSubmitting) return null;

    emit(state.copyWith(isSubmitting: true, clearActionError: true));
    try {
      final created = await _repository.createTrip(name);
      return created;
    } catch (e) {
      debugPrint('Create trip error: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            actionError: formatTripError(
              e,
              fallback: 'Could not create trip',
            ),
          ),
        );
      }
      return null;
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false));
      }
    }
  }

  Future<void> deleteTrip(String tripId) async {
    emit(state.copyWith(clearActionError: true));
    try {
      await _repository.deleteTrip(tripId);
    } catch (e) {
      debugPrint('Delete trip error: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            actionError: formatTripError(
              e,
              fallback: 'Could not delete trip',
            ),
          ),
        );
      }
    }
  }

  void clearActionError() {
    if (state.actionError != null && !isClosed) {
      emit(state.copyWith(clearActionError: true));
    }
  }

  @override
  Future<void> close() {
    _tripsSubscription?.cancel();
    return super.close();
  }
}
