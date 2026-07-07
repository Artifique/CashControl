import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class AuthService with SupabaseCrudMixin {
  User? get currentUser => client.auth.currentUser;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return runQuery(
      () => client.auth.signInWithPassword(email: email, password: password),
      'Connexion',
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String nom,
    required String prenom,
  }) async {
    return runQuery(() async {
      final response = await client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await client.from('users').upsert({
          'id': response.user!.id,
          'email': email,
          'nom': nom,
          'prenom': prenom,
          'role': 'user',
        }, onConflict: 'id');
      }

      return response;
    }, 'Inscription');
  }

  Future<void> signOut() async {
    await runQuery(() => client.auth.signOut(), 'Déconnexion');
  }

  Future<void> resetPassword(String email) async {
    await runQuery(
      () => client.auth.resetPasswordForEmail(email),
      'Réinitialisation du mot de passe',
    );
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    return runQuery(() async {
      final data = await client
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (data == null) return null;
      return UserModel.fromJson(data);
    }, 'Chargement du profil');
  }

  Future<UserModel> updateUserProfile({
    required String nom,
    required String prenom,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw const ServiceException('Utilisateur non authentifié');
    }

    return runQuery(() async {
      final response = await client
          .from('users')
          .update({'nom': nom, 'prenom': prenom})
          .eq('id', user.id)
          .select()
          .single();
      return UserModel.fromJson(response);
    }, 'Mise à jour du profil');
  }

  Future<void> updatePassword(String newPassword) async {
    await runQuery(
      () => client.auth.updateUser(UserAttributes(password: newPassword)),
      'Mise à jour du mot de passe',
    );
  }
}
