import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_place_model.dart';

String formatTripError(Object error, {required String fallback}) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied by Firestore security rules (${error.code}). Please make sure you are signed in and rules allow access to your trips.';
      case 'unavailable':
        return 'Firestore is currently unreachable (${error.code}). Check your internet connection and try again.';
      case 'unauthenticated':
        return 'Verification failed (${error.code}). Check App Check or Firebase Auth configuration.';
      default:
        final details = error.message;
        return details != null && details.isNotEmpty
            ? '$fallback (${error.code}: $details)'
            : '$fallback (${error.code})';
    }
  }
  return '$fallback ($error)';
}

abstract class TripRepository {
  Stream<List<TripModel>> watchTrips();
  Future<TripModel> createTrip(String name);
  Future<void> deleteTrip(String tripId);

  Stream<List<TripPlaceModel>> watchPlaces(String tripId);
  Future<void> addPlace(String tripId, String name);
  Future<void> togglePlaceVisited(String tripId, String placeId);
  Future<void> deletePlace(String tripId, String placeId);
}

class FirestoreTripRepository implements TripRepository {
  FirestoreTripRepository({
    required AuthRepository authRepository,
    FirebaseFirestore? firestore,
  })  : _authRepository = authRepository,
        _firestore = firestore;

  final AuthRepository _authRepository;
  final FirebaseFirestore? _firestore;

  final LocalTripRepository _guestFallback = LocalTripRepository();

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  String? get _uid => _authRepository.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _tripsRefFor(String uid) =>
      _db.collection('users').doc(uid).collection('trips');

  CollectionReference<Map<String, dynamic>> _placesRefFor(
    String uid,
    String tripId,
  ) =>
      _tripsRefFor(uid).doc(tripId).collection('places');

  @override
  Stream<List<TripModel>> watchTrips() {
    return _authRepository.authStateChanges.asyncExpand((authUser) {
      if (authUser == null) {
        return _guestFallback.watchTrips();
      }
      return _tripsRefFor(authUser.uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs.map(TripModel.fromFirestore).toList());
    });
  }

  @override
  Future<TripModel> createTrip(String name) async {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.createTrip(name);
    }

    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Trip name cannot be empty.');
    }

    final now = DateTime.now();
    final docRef = _tripsRefFor(uid).doc();
    await docRef.set({
      'name': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
      'totalPlaces': 0,
      'visitedPlaces': 0,
    });

    return TripModel(
      id: docRef.id,
      name: trimmed,
      createdAt: now,
      totalPlaces: 0,
      visitedPlaces: 0,
    );
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.deleteTrip(tripId);
    }

    final placesSnapshot = await _placesRefFor(uid, tripId).get();
    final docs = placesSnapshot.docs;

    const batchLimit = 450;
    for (var i = 0; i < docs.length; i += batchLimit) {
      final batch = _db.batch();
      final end = math.min(i + batchLimit, docs.length);
      for (var j = i; j < end; j++) {
        batch.delete(docs[j].reference);
      }
      if (end == docs.length) {
        batch.delete(_tripsRefFor(uid).doc(tripId));
      }
      await batch.commit();
    }

    if (docs.isEmpty) {
      await _tripsRefFor(uid).doc(tripId).delete();
    }
  }

  @override
  Stream<List<TripPlaceModel>> watchPlaces(String tripId) {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.watchPlaces(tripId);
    }

    return _placesRefFor(uid, tripId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(TripPlaceModel.fromFirestore).toList(),
        );
  }

  @override
  Future<void> addPlace(String tripId, String name) async {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.addPlace(tripId, name);
    }

    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Place name cannot be empty.');
    }

    final tripRef = _tripsRefFor(uid).doc(tripId);
    final placeRef = _placesRefFor(uid, tripId).doc();

    await _db.runTransaction((tx) async {
      final tripSnap = await tx.get(tripRef);
      if (!tripSnap.exists) {
        throw StateError('Trip not found.');
      }
      final tripData = tripSnap.data() ?? const <String, dynamic>{};
      final currentTotal =
          math.max(0, (tripData['totalPlaces'] as num?)?.toInt() ?? 0);

      tx.set(placeRef, {
        'name': trimmed,
        'visited': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(tripRef, {'totalPlaces': currentTotal + 1});
    });
  }

  @override
  Future<void> togglePlaceVisited(String tripId, String placeId) async {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.togglePlaceVisited(tripId, placeId);
    }

    final tripRef = _tripsRefFor(uid).doc(tripId);
    final placeRef = _placesRefFor(uid, tripId).doc(placeId);

    await _db.runTransaction((tx) async {
      final placeSnap = await tx.get(placeRef);
      if (!placeSnap.exists) return;

      final tripSnap = await tx.get(tripRef);
      if (!tripSnap.exists) return;

      final currentVisited = placeSnap.data()?['visited'] as bool? ?? false;
      final nextVisited = !currentVisited;

      final tripData = tripSnap.data() ?? const <String, dynamic>{};
      final total =
          math.max(0, (tripData['totalPlaces'] as num?)?.toInt() ?? 0);
      final visited =
          math.max(0, (tripData['visitedPlaces'] as num?)?.toInt() ?? 0);
      final updatedVisited =
          (visited + (nextVisited ? 1 : -1)).clamp(0, total);

      tx.update(placeRef, {'visited': nextVisited});
      tx.update(tripRef, {'visitedPlaces': updatedVisited});
    });
  }

  @override
  Future<void> deletePlace(String tripId, String placeId) async {
    final uid = _uid;
    if (uid == null) {
      return _guestFallback.deletePlace(tripId, placeId);
    }

    final tripRef = _tripsRefFor(uid).doc(tripId);
    final placeRef = _placesRefFor(uid, tripId).doc(placeId);

    await _db.runTransaction((tx) async {
      final placeSnap = await tx.get(placeRef);
      if (!placeSnap.exists) return;

      final tripSnap = await tx.get(tripRef);
      final wasVisited = placeSnap.data()?['visited'] as bool? ?? false;

      tx.delete(placeRef);

      if (tripSnap.exists) {
        final tripData = tripSnap.data() ?? const <String, dynamic>{};
        final total =
            math.max(0, (tripData['totalPlaces'] as num?)?.toInt() ?? 0);
        final visited =
            math.max(0, (tripData['visitedPlaces'] as num?)?.toInt() ?? 0);
        final nextTotal = math.max(0, total - 1);
        final nextVisited =
            (visited - (wasVisited ? 1 : 0)).clamp(0, nextTotal);

        tx.update(tripRef, {
          'totalPlaces': nextTotal,
          'visitedPlaces': nextVisited,
        });
      }
    });
  }
}

class LocalTripRepository implements TripRepository {
  final List<TripModel> _trips = [];
  final Map<String, List<TripPlaceModel>> _places = {};
  final _tripsController = StreamController<List<TripModel>>.broadcast();
  final _placesControllers =
      <String, StreamController<List<TripPlaceModel>>>{};
  int _seq = 0;

  void _emitTrips() {
    if (!_tripsController.isClosed) {
      _tripsController.add(List.unmodifiable(_trips));
    }
  }

  void _emitPlaces(String tripId) {
    final ctrl = _placesControllers[tripId];
    if (ctrl != null && !ctrl.isClosed) {
      ctrl.add(List.unmodifiable(_places[tripId] ?? const []));
    }
  }

  @override
  Stream<List<TripModel>> watchTrips() async* {
    yield List.unmodifiable(_trips);
    yield* _tripsController.stream;
  }

  @override
  Future<TripModel> createTrip(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Trip name cannot be empty.');
    }
    final trip = TripModel(
      id: 'local_trip_${++_seq}',
      name: trimmed,
      createdAt: DateTime.now(),
    );
    _trips.insert(0, trip);
    _places[trip.id] = [];
    _emitTrips();
    return trip;
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    _trips.removeWhere((t) => t.id == tripId);
    _places.remove(tripId);
    _emitTrips();
  }

  @override
  Stream<List<TripPlaceModel>> watchPlaces(String tripId) async* {
    final ctrl = _placesControllers.putIfAbsent(
      tripId,
      () => StreamController<List<TripPlaceModel>>.broadcast(),
    );
    yield List.unmodifiable(_places[tripId] ?? const []);
    yield* ctrl.stream;
  }

  void _syncTripCounts(String tripId) {
    final idx = _trips.indexWhere((t) => t.id == tripId);
    if (idx == -1) return;
    final list = _places[tripId] ?? const [];
    final visited = list.where((p) => p.visited).length;
    _trips[idx] = _trips[idx].copyWith(
      totalPlaces: list.length,
      visitedPlaces: visited,
    );
    _emitTrips();
  }

  @override
  Future<void> addPlace(String tripId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Place name cannot be empty.');
    }
    final list = _places.putIfAbsent(tripId, () => []);
    list.add(
      TripPlaceModel(
        id: 'local_place_${++_seq}',
        name: trimmed,
        visited: false,
        createdAt: DateTime.now(),
      ),
    );
    _syncTripCounts(tripId);
    _emitPlaces(tripId);
  }

  @override
  Future<void> togglePlaceVisited(String tripId, String placeId) async {
    final list = _places[tripId];
    if (list == null) return;
    final idx = list.indexWhere((p) => p.id == placeId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(visited: !list[idx].visited);
    _syncTripCounts(tripId);
    _emitPlaces(tripId);
  }

  @override
  Future<void> deletePlace(String tripId, String placeId) async {
    final list = _places[tripId];
    if (list == null) return;
    list.removeWhere((p) => p.id == placeId);
    _syncTripCounts(tripId);
    _emitPlaces(tripId);
  }
}
