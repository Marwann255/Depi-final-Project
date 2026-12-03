import 'package:firebase_auth/firebase_auth.dart';

class AuthUserModel {
  const AuthUserModel({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
    this.isAnonymous = false,
    this.providerId = 'google',
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;
  final bool isAnonymous;
  final String providerId;

  factory AuthUserModel.fromFirebaseUser(User user) {
    final provider = user.isAnonymous
        ? 'anonymous'
        : (user.providerData.isNotEmpty
              ? user.providerData.first.providerId
              : 'firebase');

    return AuthUserModel(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoUrl: user.photoURL,
      isAnonymous: user.isAnonymous,
      providerId: provider,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthUserModel &&
        other.uid == uid &&
        other.displayName == displayName &&
        other.email == email &&
        other.photoUrl == photoUrl &&
        other.isAnonymous == isAnonymous &&
        other.providerId == providerId;
  }

  @override
  int get hashCode =>
      Object.hash(uid, displayName, email, photoUrl, isAnonymous, providerId);
}
