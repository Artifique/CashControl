import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String nom,
    required String prenom,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user != null) {
      // Insertion du profil étendu dans la table 'users'
      await _client.from('users').insert({
        'id': response.user!.id,
        'email': email,
        'nom': nom,
        'prenom': prenom,
        'role': 'user',
        'dateCreation': DateTime.now().toIso8601String(),
      });
    }

    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final data = await _client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();
      return UserModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> updateUserProfile({
    required String nom,
    required String prenom,
  }) async {
    final user = currentUser;
    if (user == null) return;

    await _client.from('users').update({
      'nom': nom,
      'prenom': prenom,
    }).eq('id', user.id);
  }

  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}
