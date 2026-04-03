import '../../services/supabase_service.dart';

/// Business logic for authentication workflows.
///
/// This keeps UI code in `screens/` lean and makes it easier to test.
class AuthProvider {
  AuthProvider._();

  static final AuthProvider instance = AuthProvider._();

  Future<void> signIn({
    required String email,
    required String password,
  }) {
    return SupabaseService.instance.signIn(email: email, password: password);
  }

  Future<void> signUp({
    required String email,
    required String password,
  }) {
    return SupabaseService.instance.signUp(email: email, password: password);
  }

  Future<void> signOut() => SupabaseService.instance.signOut();

  Future<void> resetPassword({required String email}) {
    return SupabaseService.instance.resetPassword(email: email);
  }

  Future<void> updatePassword({required String newPassword}) {
    return SupabaseService.instance.updatePassword(newPassword: newPassword);
  }
}
