import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// User-friendly exception thrown when a Firebase Authentication action fails.
class AuthFailureException implements Exception {
  final String message;

  const AuthFailureException(this.message);

  @override
  String toString() => message;
}

/// Handles Firebase Email/Password authentication and user profile persistence.
class AuthService {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  /// Emits the current [User] whenever the sign-in state changes.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Returns the currently signed-in [User], or `null` if signed out.
  User? get currentUser => _firebaseAuth.currentUser;

  /// Signs in an existing user using [email] and [password].
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailureException(
        'Unable to sign in right now. Please try again.',
      );
    }
  }

  /// Creates a new user account and saves initial profile data in Firestore.
  Future<UserCredential> signUpWithEmailAndPassword({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      final String trimmedName = name.trim();
      final String trimmedPhone = phone.trim();
      final String trimmedEmail = email.trim();
      final User? createdUser = credential.user;

      if (createdUser != null) {
        if (trimmedName.isNotEmpty) {
          try {
            await createdUser.updateDisplayName(trimmedName);
            await createdUser.reload();
          } catch (_) {
            // Account creation already succeeded; ignore display name sync errors.
          }
        }

        await _firestore.collection('users').doc(createdUser.uid).set({
          'uid': createdUser.uid,
          'name': trimmedName,
          'phone': trimmedPhone,
          'email': trimmedEmail,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } on FirebaseException catch (e) {
      throw AuthFailureException(
        e.message ?? 'Account created, but failed to save profile data.',
      );
    } catch (_) {
      throw const AuthFailureException(
        'Unable to create your account right now. Please try again.',
      );
    }
  }

  /// Saves or updates the user's latitude and longitude in Firestore.
  Future<void> saveUserLocation({
    required String uid,
    required double lat,
    required double lng,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'lat': lat,
        'lng': lng,
        'locationUpdatedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw AuthFailureException(
        e.message ?? 'Failed to save your location. Please try again.',
      );
    } catch (_) {
      throw const AuthFailureException(
        'Unable to save location right now. Please try again.',
      );
    }
  }

  /// Signs out the current user from Firebase Authentication.
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailureException(
        'Unable to sign out right now. Please try again.',
      );
    }
  }

  String _mapAuthError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check and try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console yet.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return exception.message ?? 'Authentication failed. Please try again.';
    }
  }
}
