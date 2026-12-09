import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:cadavre_exquisite/data/repositories/auth/auth_repository.dart';
import 'package:cadavre_exquisite/data/services/google_sign_in_service.dart';
import 'package:cadavre_exquisite/domain/models/auth_error.dart';

/// [AuthRepository] backed by Firebase Auth, with Google accounts linked
/// through [GoogleSignInService] and Apple accounts through Firebase's own
/// Sign in with Apple flow (the native sheet on iOS).
class AuthRepositoryFirebase extends AuthRepository {
  AuthRepositoryFirebase({
    required GoogleSignInService googleSignIn,
    FirebaseAuth? auth,
  })  : _googleSignIn = googleSignIn,
        _auth = auth ?? FirebaseAuth.instance {
    _subscription = _auth.authStateChanges().listen((user) {
      _isReady = true;
      _isAuthenticated = user != null;
      notifyListeners();
    });
  }

  final GoogleSignInService _googleSignIn;
  final FirebaseAuth _auth;
  late final StreamSubscription<User?> _subscription;

  bool _isReady = false;
  bool _isAuthenticated = false;

  /// The authorization code of the last Apple [reauthenticate], used by
  /// [deleteAccount] to revoke the app's Apple tokens.
  String? _appleAuthorizationCode;

  /// Error codes Firebase uses when the user dismisses the Apple sheet.
  static const Set<String> _appleCanceledCodes = {
    'canceled',
    'web-context-canceled',
  };

  /// Only the email is requested: the app keys users by it, and shows
  /// nicknames instead of names. It may be an Apple private relay address.
  static AppleAuthProvider _appleProvider() =>
      AppleAuthProvider()..addScope('email');

  @override
  bool get isReady => _isReady;

  @override
  bool get isAuthenticated => _isAuthenticated;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  bool get usesPassword =>
      _auth.currentUser?.providerData
          .any((info) => info.providerId == EmailAuthProvider.PROVIDER_ID) ??
      false;

  @override
  bool get usesApple =>
      !usesPassword &&
      (_auth.currentUser?.providerData
              .any((info) => info.providerId == AppleAuthProvider.PROVIDER_ID) ??
          false);

  /// Runs [action], turning Firebase Auth failures into [AuthException]s.
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_codeOf(e), message: e.message);
    }
  }

  static AuthErrorCode _codeOf(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return AuthErrorCode.invalidCredentials;
      case 'weak-password':
        return AuthErrorCode.weakPassword;
      default:
        return AuthErrorCode.other;
    }
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _guard(() => _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) =>
      _guard(() => _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<bool> signInWithGoogle() => _guard(() async {
        final idToken = await _googleSignIn.authenticate();
        if (idToken == null) return false;
        await _auth.signInWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        );
        return true;
      });

  @override
  Future<bool> signInWithApple() => _guard(() async {
        try {
          await _auth.signInWithProvider(_appleProvider());
          return true;
        } on FirebaseAuthException catch (e) {
          if (_appleCanceledCodes.contains(e.code)) return false;
          rethrow;
        }
      });

  @override
  Future<bool> reauthenticate({String? password}) => _guard(() async {
        final user = _auth.currentUser!;
        if (password == null && usesApple) {
          try {
            final result =
                await user.reauthenticateWithProvider(_appleProvider());
            _appleAuthorizationCode =
                result.additionalUserInfo?.authorizationCode;
            return true;
          } on FirebaseAuthException catch (e) {
            if (_appleCanceledCodes.contains(e.code)) return false;
            rethrow;
          }
        }
        final AuthCredential credential;
        if (password != null) {
          credential = EmailAuthProvider.credential(
            email: user.email!,
            password: password,
          );
        } else {
          final idToken = await _googleSignIn.authenticate();
          if (idToken == null) return false;
          credential = GoogleAuthProvider.credential(idToken: idToken);
        }
        await user.reauthenticateWithCredential(credential);
        return true;
      });

  /// The `anonymizeDeletedUser` Cloud Function then removes the user's
  /// email from Firestore.
  @override
  Future<void> deleteAccount() => _guard(() async {
        final appleCode = _appleAuthorizationCode;
        _appleAuthorizationCode = null;
        if (appleCode != null) {
          // A failed revocation must not leave the user unable to delete
          // the account: they can still revoke it in their Apple settings.
          try {
            await _auth.revokeTokenWithAuthorizationCode(appleCode);
          } on FirebaseAuthException catch (e) {
            debugPrint('AuthRepository: Apple token revocation failed: '
                '${e.code} ${e.message}');
          }
        }
        await _auth.currentUser!.delete();
        await _googleSignIn.signOut();
      });

  @override
  Future<void> signOut() => _guard(() async {
        await _googleSignIn.signOut();
        await _auth.signOut();
      });

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
