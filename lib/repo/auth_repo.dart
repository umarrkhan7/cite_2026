import 'package:supabase_flutter/supabase_flutter.dart';

import 'base_repo.dart';

class AuthRepo extends BaseRepo {
  User? get currentUser => db.auth.currentUser;
  bool get isLoggedIn => db.auth.currentSession != null;
  Stream<AuthState> get authChanges => db.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      guard(() => db.auth.signInWithPassword(email: email, password: password));

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? displayName,
  }) => guard(
    () => db.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': ?displayName},
    ),
  );

  Future<void> signOut() => guard(() => db.auth.signOut());
}
