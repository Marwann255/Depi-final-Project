import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.isGuest = false,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final bool isGuest;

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
      isGuest: true,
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
      isGuest: user.isAnonymous,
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
      isGuest: data['isGuest'] as bool? ?? (authUser?.isAnonymous ?? false),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'isGuest': isGuest,
      // 'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    bool? isGuest,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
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
        other.isGuest == isGuest;
  }

  @override
  int get hashCode => Object.hash(id, name, email, photoUrl, isGuest);
}
