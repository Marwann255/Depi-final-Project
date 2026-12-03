import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';

abstract class ProfileRepository {
  Stream<UserProfileModel> watchProfile();
  Future<UserProfileModel> getProfile();
  Future<UserProfileModel> syncProfileFromAuth(AuthUserModel user);
  Future<UserProfileModel> updateProfile({
    required String name,
    String? bio,
    String? favoriteEra,
    String? themePreference,
  });
  Future<void> incrementScannedArtifacts();
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({
    required AuthRepository authRepository,
    FirebaseFirestore? firestore,
  })  : _authRepository = authRepository,
        _firestore = firestore;

  final AuthRepository _authRepository;
  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _userTrips(String uid) =>
      _userDoc(uid).collection('trips');

  @override
  Stream<UserProfileModel> watchProfile() {
    return _authRepository.authStateChanges.asyncExpand((authUser) {
      if (authUser == null) {
        return Stream.value(UserProfileModel.guest());
      }

      return _watchAuthenticatedProfile(authUser);
    });
  }

  Stream<UserProfileModel> _watchAuthenticatedProfile(AuthUserModel authUser) {
    final controller = StreamController<UserProfileModel>();
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? userSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? tripsSub;

    UserProfileModel baseProfile = UserProfileModel.fromAuthUser(authUser);
    var tripsCount = 0;
    var placesVisited = 0;

    void emitMerged() {
      if (!controller.isClosed) {
        controller.add(
          baseProfile.copyWith(
            tripsCount: tripsCount,
            placesVisited: placesVisited,
          ),
        );
      }
    }

    syncProfileFromAuth(authUser).then((synced) {
      baseProfile = synced;
      emitMerged();
    }).catchError((Object e) {
      debugPrint('Profile initial sync error: $e');
      emitMerged();
    });

    userSub = _userDoc(authUser.uid).snapshots().listen(
      (doc) {
        if (doc.exists) {
          baseProfile = UserProfileModel.fromFirestore(doc, authUser: authUser);
          emitMerged();
        }
      },
      onError: (Object error) {
        debugPrint('Profile stream error: $error');
        emitMerged();
      },
    );

    tripsSub = _userTrips(authUser.uid).snapshots().listen(
      (snapshot) {
        tripsCount = snapshot.docs.length;
        placesVisited = snapshot.docs.fold<int>(0, (total, doc) {
          final rawVisited = (doc.data()['visitedPlaces'] as num?)?.toInt() ?? 0;
          return total + (rawVisited < 0 ? 0 : rawVisited);
        });
        emitMerged();
      },
      onError: (Object error) {
        debugPrint('Profile trips stats stream error: $error');
      },
    );

    controller.onCancel = () async {
      await userSub?.cancel();
      await tripsSub?.cancel();
      await controller.close();
    };

    return controller.stream;
  }

  @override
  Future<UserProfileModel> getProfile() async {
    final authUser = _authRepository.currentUser;
    if (authUser == null) {
      return UserProfileModel.guest();
    }

    final profile = await syncProfileFromAuth(authUser);
    try {
      final tripsSnap = await _userTrips(authUser.uid).get();
      final placesVisited = tripsSnap.docs.fold<int>(0, (total, doc) {
        final rawVisited = (doc.data()['visitedPlaces'] as num?)?.toInt() ?? 0;
        return total + (rawVisited < 0 ? 0 : rawVisited);
      });
      return profile.copyWith(
        tripsCount: tripsSnap.docs.length,
        placesVisited: placesVisited,
      );
    } catch (_) {
      return profile;
    }
  }

  @override
  Future<UserProfileModel> syncProfileFromAuth(AuthUserModel user) async {
    final docRef = _userDoc(user.uid);
    final snapshot = await docRef.get();
    final fallback = UserProfileModel.fromAuthUser(user);

    if (!snapshot.exists) {
      await docRef.set({
        ...fallback.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
      final createdSnap = await docRef.get();
      return createdSnap.exists
          ? UserProfileModel.fromFirestore(createdSnap, authUser: user)
          : fallback;
    }

    final existing = UserProfileModel.fromFirestore(snapshot, authUser: user);
    final updates = <String, dynamic>{
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isGuest': user.isAnonymous,
      'authProvider': user.providerId,
    };

    if ((user.email?.trim().isNotEmpty ?? false) &&
        existing.email != user.email!.trim()) {
      updates['email'] = user.email!.trim();
    }
    if ((user.photoUrl?.trim().isNotEmpty ?? false) &&
        existing.photoUrl != user.photoUrl!.trim()) {
      updates['photoUrl'] = user.photoUrl!.trim();
    }
    if ((snapshot.data()?['name'] as String? ?? '').trim().isEmpty &&
        (user.displayName?.trim().isNotEmpty ?? false)) {
      updates['name'] = user.displayName!.trim();
    }

    await docRef.set(updates, SetOptions(merge: true));
    final refreshed = await docRef.get();
    return refreshed.exists
        ? UserProfileModel.fromFirestore(refreshed, authUser: user)
        : existing;
  }

  @override
  Future<UserProfileModel> updateProfile({
    required String name,
    String? bio,
    String? favoriteEra,
    String? themePreference,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Name cannot be empty.');
    }

    final authUser = _authRepository.currentUser;
    if (authUser == null) {
      return UserProfileModel.guest().copyWith(
        name: trimmedName,
        bio: bio?.trim(),
        favoriteEra: favoriteEra?.trim(),
        themePreference: themePreference,
      );
    }

    final docRef = _userDoc(authUser.uid);
    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      await syncProfileFromAuth(authUser);
    }

    final updates = <String, dynamic>{
      'name': trimmedName,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (bio != null) {
      updates['bio'] = bio.trim();
    }
    if (favoriteEra != null && favoriteEra.trim().isNotEmpty) {
      updates['favoriteEra'] = favoriteEra.trim();
    }
    if (themePreference != null) {
      updates['themePreference'] = themePreference;
    }

    await docRef.set(updates, SetOptions(merge: true));
    await _authRepository.updateDisplayName(trimmedName);

    return getProfile();
  }

  @override
  Future<void> incrementScannedArtifacts() async {
    final authUser = _authRepository.currentUser;
    if (authUser == null) return;

    final docRef = _userDoc(authUser.uid);
    final docSnap = await docRef.get();
    if (!docSnap.exists) {
      await syncProfileFromAuth(authUser);
    }

    await docRef.set({
      'artifactsScanned': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository({UserProfileModel? initialProfile})
      : _profile = initialProfile ?? UserProfileModel.guest();

  UserProfileModel _profile;
  final _controller = StreamController<UserProfileModel>.broadcast();

  @override
  Stream<UserProfileModel> watchProfile() async* {
    yield _profile;
    yield* _controller.stream;
  }

  @override
  Future<UserProfileModel> getProfile() async => _profile;

  @override
  Future<UserProfileModel> syncProfileFromAuth(AuthUserModel user) async {
    _profile = UserProfileModel.fromAuthUser(user);
    _controller.add(_profile);
    return _profile;
  }

  @override
  Future<UserProfileModel> updateProfile({
    required String name,
    String? bio,
    String? favoriteEra,
    String? themePreference,
  }) async {
    _profile = _profile.copyWith(
      name: name.trim(),
      bio: bio?.trim() ?? _profile.bio,
      favoriteEra: favoriteEra?.trim() ?? _profile.favoriteEra,
      themePreference: themePreference ?? _profile.themePreference,
    );
    _controller.add(_profile);
    return _profile;
  }

  @override
  Future<void> incrementScannedArtifacts() async {
    _profile = _profile.copyWith(
      artifactsScanned: _profile.artifactsScanned + 1,
    );
    _controller.add(_profile);
  }
}
