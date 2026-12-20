abstract interface class AuthRepository {
  bool get isConfigured;

  AuthUser? get currentUser;

  Stream<AuthUser?> authStateChanges();

  Future<void> signIn({required String email, required String password});

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();
}

class AuthUser {
  const AuthUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;
}

class FirebaseConfigurationRequired implements Exception {
  const FirebaseConfigurationRequired();
}
