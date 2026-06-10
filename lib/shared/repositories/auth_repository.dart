import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/enums.dart';
import '../models/profile.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  UserRole getRoleFromUser(User user) {
    final role = user.appMetadata['role'] as String?;
    return UserRole.fromString(role);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String locale = 'ar',
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'locale': locale,
      },
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<User?> refreshSession() async {
    final response = await _client.auth.refreshSession();
    return response.user;
  }
}
