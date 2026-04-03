import 'package:supabase_flutter/supabase_flutter.dart';

/// A thin wrapper around the Supabase client.
///
/// This helps centralize all Supabase-related logic (auth, realtime, database)
/// and makes it easier to mock/test in the future.
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  /// The shared Supabase client (initialized in `main.dart`).
  SupabaseClient get client => Supabase.instance.client;

  /// Sign in with email/password.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email/password.
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    await client.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Sign out the current session.
  Future<void> signOut() => client.auth.signOut();

  /// Send password reset email.
  Future<void> resetPassword({required String email}) async {
    await client.auth.resetPasswordForEmail(email);
  }

  /// Update user password (requires authenticated session).
  Future<void> updatePassword({required String newPassword}) async {
    await client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}
