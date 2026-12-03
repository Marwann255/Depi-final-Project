import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.bio = '',
    this.favoriteEra = 'New Kingdom',
    this.isGuest = false,
    this.authProvider = 'google',
    this.artifactsScanned = 0,
    this.tripsCount = 0,
    this.placesVisited = 0,
    this.themePreference = 'dark',
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String bio;
  final String favoriteEra;
  final bool isGuest;
  final String authProvider;
  final int artifactsScanned;
  final int tripsCount;
  final int placesVisited;
  final String themePreference;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Explorer';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserProfileModel.guest() {
    return const UserProfileModel(
      id: 'user_guest',
      name: 'Pharoh Explorer',
      email: 'Guest Mode · Sign in to sync across devices',
      bio: 'Discovering ancient Egyptian monuments and artifacts.',
      favoriteEra: 'New Kingdom',
      isGuest: true,
      authProvider: 'guest',
    );
  }

  factory UserProfileModel.fromAuthUser(AuthUserModel user) {
    final fallbackName = user.isAnonymous
        ? 'Pharoh Explorer'
        : ((user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : 'Pharoh Explorer');
    final fallbackEmail = user.isAnonymous
        ? 'Anonymous Explorer'
        : ((user.email?.trim().isNotEmpty ?? false)
              ? user.email!.trim()
              : 'No email linked');

    return UserProfileModel(
      id: user.uid,
      name: fallbackName,
      email: fallbackEmail,
      photoUrl: user.photoUrl,
      bio: 'Discovering ancient Egyptian monuments and artifacts.',
      favoriteEra: 'New Kingdom',
      isGuest: user.isAnonymous,
      authProvider: user.providerId,
    );
  }

  factory UserProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    AuthUserModel? authUser,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawName = (data['name'] as String?)?.trim();
    final rawEmail = (data['email'] as String?)?.trim();
    final rawPhoto = (data['photoUrl'] as String?)?.trim();

    final authFallback = authUser != null
        ? UserProfileModel.fromAuthUser(authUser)
        : null;

    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      return null;
    }

    return UserProfileModel(
      id: doc.id,
      name: (rawName != null && rawName.isNotEmpty)
          ? rawName
          : (authFallback?.name ?? 'Pharoh Explorer'),
      email: (rawEmail != null && rawEmail.isNotEmpty)
          ? rawEmail
          : (authFallback?.email ?? ''),
      photoUrl: (rawPhoto != null && rawPhoto.isNotEmpty)
          ? rawPhoto
          : authFallback?.photoUrl,
      bio: (data['bio'] as String?)?.trim() ??
          'Discovering ancient Egyptian monuments and artifacts.',
      favoriteEra: (data['favoriteEra'] as String?)?.trim().isNotEmpty == true
          ? (data['favoriteEra'] as String).trim()
          : 'New Kingdom',
      isGuest: data['isGuest'] as bool? ?? (authUser?.isAnonymous ?? false),
      authProvider:
          (data['authProvider'] as String?)?.trim() ??
          (authUser?.providerId ?? 'google'),
      artifactsScanned: (data['artifactsScanned'] as num?)?.toInt() ?? 0,
      tripsCount: (data['tripsCount'] as num?)?.toInt() ?? 0,
      placesVisited: (data['placesVisited'] as num?)?.toInt() ?? 0,
      themePreference:
          (data['themePreference'] as String?)?.trim() ?? 'dark',
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
      lastLoginAt: parseDate(data['lastLoginAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'favoriteEra': favoriteEra,
      'isGuest': isGuest,
      'authProvider': authProvider,
      'artifactsScanned': artifactsScanned,
      'tripsCount': tripsCount,
      'placesVisited': placesVisited,
      'themePreference': themePreference,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? bio,
    String? favoriteEra,
    bool? isGuest,
    String? authProvider,
    int? artifactsScanned,
    int? tripsCount,
    int? placesVisited,
    String? themePreference,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      bio: bio ?? this.bio,
      favoriteEra: favoriteEra ?? this.favoriteEra,
      isGuest: isGuest ?? this.isGuest,
      authProvider: authProvider ?? this.authProvider,
      artifactsScanned: artifactsScanned ?? this.artifactsScanned,
      tripsCount: tripsCount ?? this.tripsCount,
      placesVisited: placesVisited ?? this.placesVisited,
      themePreference: themePreference ?? this.themePreference,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfileModel &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.photoUrl == photoUrl &&
        other.bio == bio &&
        other.favoriteEra == favoriteEra &&
        other.isGuest == isGuest &&
        other.authProvider == authProvider &&
        other.artifactsScanned == artifactsScanned &&
        other.tripsCount == tripsCount &&
        other.placesVisited == placesVisited &&
        other.themePreference == themePreference &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.lastLoginAt == lastLoginAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    photoUrl,
    bio,
    favoriteEra,
    isGuest,
    authProvider,
    artifactsScanned,
    tripsCount,
    placesVisited,
    themePreference,
    createdAt,
    updatedAt,
    lastLoginAt,
  );
}
