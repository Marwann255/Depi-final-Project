import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_place_model.dart';

String formatTripError(Object error, {required String fallback}) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied by Firestore security rules (${error.code}). Check your rules for the "trips" collection.';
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
  FirestoreTripRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _tripsRef =>
      _firestore.collection('trips');

  CollectionReference<Map<String, dynamic>> _placesRef(String tripId) =>
      _tripsRef.doc(tripId).collection('places');

  @override
  Stream<List<TripModel>> watchTrips() {
    return _tripsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TripModel.fromFirestore).toList());
  }

  @override
  Future<TripModel> createTrip(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Trip name cannot be empty.');
    }

    final now = DateTime.now();
    final docRef = _tripsRef.doc();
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
    final placesSnapshot = await _placesRef(tripId).get();
    final docs = placesSnapshot.docs;

    const batchLimit = 450;
    for (var i = 0; i < docs.length; i += batchLimit) {
      final batch = _firestore.batch();
      final end = math.min(i + batchLimit, docs.length);
      for (var j = i; j < end; j++) {
        batch.delete(docs[j].reference);
      }
      if (end == docs.length) {
        batch.delete(_tripsRef.doc(tripId));
      }
      await batch.commit();
    }

    if (docs.isEmpty) {
      await _tripsRef.doc(tripId).delete();
    }
  }

  @override
  Stream<List<TripPlaceModel>> watchPlaces(String tripId) {
    return _placesRef(tripId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(TripPlaceModel.fromFirestore).toList(),
        );
  }

  @override
  Future<void> addPlace(String tripId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Place name cannot be empty.');
    }

    final tripRef = _tripsRef.doc(tripId);
    final placeRef = _placesRef(tripId).doc();

    await _firestore.runTransaction((tx) async {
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
    final tripRef = _tripsRef.doc(tripId);
    final placeRef = _placesRef(tripId).doc(placeId);

    await _firestore.runTransaction((tx) async {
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
    final tripRef = _tripsRef.doc(tripId);
    final placeRef = _placesRef(tripId).doc(placeId);

    await _firestore.runTransaction((tx) async {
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
