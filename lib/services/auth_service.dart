import 'package:firebase_auth/firebase_auth.dart';

/// User-friendly exception thrown when a Firebase Authentication action fails.
class AuthFailureException implements Exception {
  final String message;

  const AuthFailureException(this.message);

  @override
  String toString() => message;
}

/// Handles Firebase Email/Password authentication and auth state updates.
class AuthService {
  final FirebaseAuth _firebaseAuth;

  AuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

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

  /// Creates a new user account using [name], [email], and [password].
  Future<UserCredential> signUpWithEmailAndPassword({
    required String name,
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
      final User? createdUser = credential.user;
      if (trimmedName.isNotEmpty && createdUser != null) {
        try {
          await createdUser.updateDisplayName(trimmedName);
          await createdUser.reload();
        } catch (_) {
          // Account creation already succeeded; ignore display name sync errors.
        }
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailureException(_mapAuthError(e));
    } catch (_) {
      throw const AuthFailureException(
        'Unable to create your account right now. Please try again.',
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
