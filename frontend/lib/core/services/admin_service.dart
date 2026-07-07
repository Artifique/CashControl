import '../models/user_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class AdminService with SupabaseCrudMixin {
  Future<bool> _isAdmin() async {
    final uid = requireUserId();
    final data = await client.from('users').select('role').eq('id', uid).single();
    return data['role'] == 'admin';
  }

  Future<void> _requireAdmin() async {
    if (!await _isAdmin()) {
      throw const ServiceException('Accès réservé aux administrateurs');
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    await _requireAdmin();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from('users')
          .select()
          .order('dateCreation', ascending: false);
      return data.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    }, 'Chargement des utilisateurs');
  }

  Future<void> setUserActive(String userId, bool actif) async {
    await _requireAdmin();
    await runQuery(() async {
      await client.from('users').update({'actif': actif}).eq('id', userId);
    }, 'Mise à jour du statut utilisateur');
  }

  Future<void> deleteUser(String userId) async {
    await _requireAdmin();
    final uid = requireUserId();
    if (userId == uid) {
      throw const ServiceException('Vous ne pouvez pas supprimer votre propre compte');
    }
    await runQuery(() async {
      await client.from('notifications').delete().eq('userId', userId);
      await client.from('payment_reminders').delete().eq('userId', userId);
      await client.from('budgets').delete().eq('userId', userId);
      await client.from('incomes').delete().eq('userId', userId);
      await client.from('expenses').delete().eq('userId', userId);
      await client.from('categories').delete().eq('userId', userId);
      await client.from('users').delete().eq('id', userId);
    }, 'Suppression de l\'utilisateur');
  }

  Future<Map<String, dynamic>> getGlobalStats() async {
    await _requireAdmin();
    return runQuery(() async {
      final users = await client.from('users').select('id');
      final incomes = await client.from('incomes').select('montant');
      final expenses = await client.from('expenses').select('montant');

      double totalIncomes = 0;
      for (final row in incomes as List) {
        totalIncomes += (row['montant'] as num).toDouble();
      }
      double totalExpenses = 0;
      for (final row in expenses as List) {
        totalExpenses += (row['montant'] as num).toDouble();
      }

      return {
        'userCount': (users as List).length,
        'incomeCount': incomes.length,
        'expenseCount': expenses.length,
        'totalIncomes': totalIncomes,
        'totalExpenses': totalExpenses,
        'balance': totalIncomes - totalExpenses,
      };
    }, 'Chargement des statistiques globales');
  }
}
