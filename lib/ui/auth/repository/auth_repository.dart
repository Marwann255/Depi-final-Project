import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pharoh_lense/ui/auth/model/auth_user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Stream<AuthUserModel?> get authStateChanges;
  AuthUserModel? get currentUser;

  Future<AuthUserModel> signInWithGoogle();
  Future<AuthUserModel?> signInAsGuest();
  Future<void> updateDisplayName(String displayName);
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  static const _googleServerClientId =
      '752641507420-rfrv16ul40aetfv04a484nddid9obueh.apps.googleusercontent.com';

  final FirebaseAuth? _firebaseAuth;
  Future<void>? _googleSignInInit;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  Future<void> _ensureGoogleInitialized() {
    return _googleSignInInit ??= GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
  }

  @override
  Stream<AuthUserModel?> get authStateChanges => _auth.authStateChanges().map(
    (user) => user == null ? null : AuthUserModel.fromFirebaseUser(user),
  );

  @override
  AuthUserModel? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : AuthUserModel.fromFirebaseUser(user);
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    try {
      UserCredential credential;

      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        credential = await _auth.signInWithPopup(provider);
      } else {
        await _ensureGoogleInitialized();
        final googleUser = await GoogleSignIn.instance.authenticate();
        final googleAuth = googleUser.authentication;
        final idToken = googleAuth.idToken;
        if (idToken == null) {
          throw const AuthException(
            'Google did not return an ID token. Check OAuth setup.',
            code: 'missing-google-id-token',
          );
        }

        final authCred = GoogleAuthProvider.credential(idToken: idToken);
        final existing = _auth.currentUser;
        if (existing != null && existing.isAnonymous) {
          try {
            credential = await existing.linkWithCredential(authCred);
          } on FirebaseAuthException catch (e) {
            if (e.code == 'credential-already-in-use' ||
                e.code == 'email-already-in-use') {
              credential = await _auth.signInWithCredential(authCred);
            } else {
              rethrow;
            }
          }
        } else {
          credential = await _auth.signInWithCredential(authCred);
        }
      }

      final user = credential.user;
      if (user == null) {
        throw const AuthException('Sign-in succeeded without a user record.');
      }
      return AuthUserModel.fromFirebaseUser(user);
    } on AuthException {
      rethrow;
    } on GoogleSignInException catch (error) {
      final details = error.description ?? error.code.name;
      throw AuthException(
        error.code == GoogleSignInExceptionCode.canceled
            ? 'Sign-in did not complete. If this happened after choosing an account, check the Firebase SHA-1 and Google provider setup.'
            : 'Google sign-in failed: $details',
        code: error.code.name,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        'Firebase sign-in failed (${error.code}): ${error.message ?? 'Check Google provider setup in Firebase.'}',
        code: error.code,
      );
    } catch (error) {
      throw AuthException('Could not sign in with Google: $error');
    }
  }

  @override
  Future<AuthUserModel?> signInAsGuest() async {
    try {
      final existing = _auth.currentUser;
      if (existing != null) {
        return AuthUserModel.fromFirebaseUser(existing);
      }
      final credential = await _auth.signInAnonymously();
      final user = credential.user;
      return user == null ? null : AuthUserModel.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      // Allow local guest fallback when Anonymous Auth is disabled in Firebase Console.
      if (e.code == 'operation-not-allowed' ||
          e.code == 'admin-restricted-operation') {
        debugPrint('Anonymous auth disabled (${e.code}); using local guest.');
        return null;
      }
      rethrow;
    } catch (e) {
      debugPrint('Guest sign-in fallback: $e');
      return null;
    }
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.updateDisplayName(displayName);
    await user.reload();
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (e) {
        debugPrint('Google signOut skipped: $e');
      }
    }
    await _auth.signOut();
  }
}
