import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_state.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_place_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';

class TripDetailsCubit extends Cubit<TripDetailsState> {
  TripDetailsCubit(this._repository, TripModel trip)
      : super(TripDetailsState(trip: trip));

  final TripRepository _repository;
  StreamSubscription<List<TripPlaceModel>>? _placesSubscription;

  void watchPlaces() {
    _placesSubscription?.cancel();
    if (!isClosed) {
      emit(
        state.copyWith(
          status: TripDetailsStatus.loading,
          clearErrorMessage: true,
        ),
      );
    }

    _placesSubscription = _repository.watchPlaces(state.trip.id).listen(
      (places) {
        if (isClosed) return;
        final visitedCount = places.where((p) => p.visited).length;
        emit(
          state.copyWith(
            status: TripDetailsStatus.loaded,
            places: places,
            trip: state.trip.copyWith(
              totalPlaces: places.length,
              visitedPlaces: visitedCount,
            ),
            clearErrorMessage: true,
          ),
        );
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Places stream error: $error');
        if (isClosed) return;
        emit(
          state.copyWith(
            status: TripDetailsStatus.error,
            errorMessage: formatTripError(
              error,
              fallback: 'Failed to load places',
            ),
          ),
        );
      },
    );
  }

  Future<void> addPlace(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty || state.isSubmitting) return;

    emit(state.copyWith(isSubmitting: true, clearActionError: true));
    try {
      await _repository.addPlace(state.trip.id, name);
    } catch (e) {
      debugPrint('Add place error: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            actionError: formatTripError(e, fallback: 'Could not add place'),
          ),
        );
      }
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false));
      }
    }
  }

  Future<void> toggleVisited(TripPlaceModel place) async {
    emit(state.copyWith(clearActionError: true));
    try {
      await _repository.togglePlaceVisited(state.trip.id, place.id);
    } catch (e) {
      debugPrint('Toggle place error: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            actionError: formatTripError(
              e,
              fallback: 'Could not update place status',
            ),
          ),
        );
      }
    }
  }

  Future<void> deletePlace(TripPlaceModel place) async {
    emit(state.copyWith(clearActionError: true));
    try {
      await _repository.deletePlace(state.trip.id, place.id);
    } catch (e) {
      debugPrint('Delete place error: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            actionError: formatTripError(
              e,
              fallback: 'Could not delete place',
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
    _placesSubscription?.cancel();
    return super.close();
  }
}
