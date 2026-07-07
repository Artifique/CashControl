import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/service_exception.dart';

/// Utilitaires partagés pour les appels Supabase CRUD.
mixin SupabaseCrudMixin {
  SupabaseClient get client => Supabase.instance.client;

  String requireUserId() {
    final uid = client.auth.currentUser?.id;
    if (uid == null) {
      throw const ServiceException('Utilisateur non authentifié');
    }
    return uid;
  }

  Future<T> runQuery<T>(Future<T> Function() action, String actionLabel) async {
    try {
      return await action();
    } on PostgrestException catch (e) {
      throw ServiceException('$actionLabel : ${e.message}', e);
    } on AuthException catch (e) {
      throw ServiceException('$actionLabel : ${e.message}', e);
    } catch (e) {
      if (e is ServiceException) rethrow;
      throw ServiceException('$actionLabel : $e', e);
    }
  }
}
