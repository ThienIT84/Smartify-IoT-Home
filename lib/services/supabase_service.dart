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

  /// Log power metrics to the database.
  Future<void> logPowerMetric(Map<String, dynamic> data) async {
    await client.from('power_metrics').insert(data);
  }

  /// Get historical power data for charts.
  Future<List<Map<String, dynamic>>> getPowerMetricsHistory({
    required String deviceId,
    int limit = 20,
  }) async {
    final response = await client
        .from('power_metrics')
        .select()
        .eq('device_id', deviceId)
        .order('recorded_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Subscribe to real-time power metrics updates.
  Stream<List<Map<String, dynamic>>> getPowerMetricsStream(String deviceId) {
    return client
        .from('power_metrics')
        .stream(primaryKey: ['id'])
        .eq('device_id', deviceId)
        .order('recorded_at', ascending: false)
        .limit(1);
  }
}

