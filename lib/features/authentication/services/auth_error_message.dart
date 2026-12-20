import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

abstract final class AuthErrorMessage {
  static String fromFirebase(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        'The email or password is incorrect. Check your details and try again.',
      'email-already-in-use' =>
        'An account already uses this email. Try signing in instead.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' =>
        'Choose a stronger password with at least 8 characters.',
      'network-request-failed' => 'Could not reach Firebase. Check your internet connection and try again.',
      'too-many-requests' =>
        'There have been too many attempts. Wait a little and try again.',
      'operation-not-allowed' =>
        'Email and password sign-in is disabled in this Firebase project.',
      _ => 'Authentication failed (${error.code}). Please try again.',
    };
  }

  static String forException(Object error) {
    return switch (error) {
      FirebaseConfigurationRequired() =>
        'Connect a Firebase project to enable authentication.',
      FirebaseAuthException authError => fromFirebase(authError),
      _ => 'The request could not be completed. Please try again.',
    };
  }
}
