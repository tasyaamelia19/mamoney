import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:supabase_flutter/supabase_flutter.dart'; 

final authProvider = riverpod.StreamProvider<User?>((ref) async* {
  // Yield initial user
  final initialUser = Supabase.instance.client.auth.currentSession?.user;
  yield initialUser;

  // Listen ke perubahan auth
  await for (final authState in Supabase.instance.client.auth.onAuthStateChange) {
    print('Auth state changed: ${authState.event}, user: ${authState.session?.user}');  // Debug
    yield authState.session?.user;
  }
});

final authServiceProvider = riverpod.Provider((ref) => AuthService());

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(email: email, password: password);
      print('Login response: ${response.user}, session: ${response.session}');  // Debug
      return null;
    } on AuthException catch (e) {
      print('Login error: ${e.message}');  // Debug
      return e.message;
    } catch (e) {
      print('Unexpected login error: $e');  // Debug
      return 'Unexpected error: $e';
    }
  }

  Future<String?> signUp(String email, String password) async {
    try {
      final response = await _supabase.auth.signUp(email: email, password: password);
      print('Sign up response: ${response.user}');  // Debug
      return null;
    } on AuthException catch (e) {
      print('Sign up error: ${e.message}');  // Debug
      return e.message;
    } catch (e) {
      print('Unexpected sign up error: $e');  // Debug
      return 'Unexpected error: $e';
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}