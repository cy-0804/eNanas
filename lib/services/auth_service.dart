import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:enanas/services/user_service.dart';

class AuthService {
  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Google Sign-In instance
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // User Service instance
  final UserService _userService = UserService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      // If user cancels the sign-in
      if (googleUser == null) {
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        await ensureUserProfileExists(userCredential.user!);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      // Handle other errors
      throw Exception('Failed to sign in with Google: ${e.toString()}');
    }
  }

  // Ensure user profile exists in Firestore
  Future<void> ensureUserProfileExists(User user) async {
    try {
      final userProfile = await _userService.getUserProfile(user.uid);

      if (userProfile == null) {
        // Create new user profile
        // Generate a username from email or display name
        String username =
            user.email?.split('@')[0] ?? 'user_${user.uid.substring(0, 6)}';
        // Ensure username is valid (alphanumeric)
        username = username.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '');
        if (username.length < 3) username = '${username}123';

        // Check if username is taken, if so append random numbers
        bool isAvailable = await _userService.isUsernameAvailable(username);
        while (!isAvailable) {
          username =
              '${username}_${DateTime.now().millisecondsSinceEpoch % 1000}';
          isAvailable = await _userService.isUsernameAvailable(username);
        }

        await _userService.createUserProfile(
          userId: user.uid,
          username: username,
          email: user.email ?? '',
          displayName: user.displayName,
        );
      }
    } catch (e) {
      debugPrint('Error ensuring user profile exists: $e');
      // Don't throw, just log. We want to try to proceed if possible.
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        // Ignore Google sign out errors (e.g. if not signed in with Google)
        debugPrint('Google sign out failed: $e');
      }
    } catch (e) {
      throw Exception('Failed to sign out: ${e.toString()}');
    }
  }

  // Check if user is signed in
  bool isSignedIn() {
    return _auth.currentUser != null;
  }

  // Get user display name
  String? getUserDisplayName() {
    return _auth.currentUser?.displayName;
  }

  // Get user email
  String? getUserEmail() {
    return _auth.currentUser?.email;
  }

  // Get user photo URL
  String? getUserPhotoUrl() {
    return _auth.currentUser?.photoURL;
  }

  // Handle Firebase Auth errors
  Exception _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return Exception(
          'An account already exists with the same email address but different sign-in credentials.',
        );
      case 'invalid-credential':
        return Exception('Incorrect username or password.');
      case 'operation-not-allowed':
        return Exception(
          'This sign-in method is not enabled. Please contact support.',
        );
      case 'user-disabled':
        return Exception('This user account has been disabled.');
      case 'user-not-found':
        return Exception('Incorrect username or password.');
      case 'wrong-password':
        return Exception('Incorrect username or password.');
      case 'invalid-verification-code':
        return Exception('Invalid verification code.');
      case 'invalid-verification-id':
        return Exception('Invalid verification ID.');
      case 'network-request-failed':
        return Exception(
          'Network error occurred. Please check your internet connection.',
        );
      default:
        return Exception('An error occurred: ${e.message}');
    }
  }

  // Sign in with username/email and password
  Future<UserCredential?> signInWithUsernamePassword(
    String usernameOrEmail,
    String password,
  ) async {
    try {
      String email;

      // Check if input looks like an email
      if (usernameOrEmail.contains('@')) {
        email = usernameOrEmail;
      } else {
        // Look up email from username
        final lookupEmail = await _userService.getEmailByUsername(
          usernameOrEmail,
        );
        if (lookupEmail == null) {
          throw Exception(
            'Username not found. Please check your username or try your email.',
          );
        }
        email = lookupEmail;
      }

      debugPrint('Attempting login for email: $email');

      // Sign in with email and password
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      debugPrint('Login Error: $e');
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  // Email and password sign in (for future use)
  Future<UserCredential?> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Failed to sign in: ${e.toString()}');
    }
  }

  // Create account with email and password (for future use)
  Future<UserCredential?> createUserWithEmailPassword(
    String email,
    String password,
  ) async {
    try {
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Failed to create account: ${e.toString()}');
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Failed to send password reset email: ${e.toString()}');
    }
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(newPassword);
      } else {
        throw Exception('No user signed in');
      }
    } on FirebaseAuthException catch (e) {
      // If requires recent login
      if (e.code == 'requires-recent-login') {
        throw Exception(
          'For security reasons, please log out and log in again to change your password.',
        );
      }
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      throw Exception('Failed to update password: ${e.toString()}');
    }
  }
}
