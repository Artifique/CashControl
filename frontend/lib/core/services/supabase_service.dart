import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/income_model.dart';
import '../models/expense_model.dart';
import '../models/budget_model.dart';
import '../models/notification_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- AUTHENTICATION ---

  Future<AuthResponse> signIn({required String email, required String password}) async {
    return await _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String nom,
    required String prenom,
  }) async {
    final response = await _client.auth.signUp(email: email, password: password);
    if (response.user != null) {
      // Insertion des détails de l'utilisateur dans la table personnalisée 'users'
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

  User? get currentUser => _client.auth.currentUser;

  Future<UserModel?> getUserProfile() async {
    final user = currentUser;
    if (user == null) return null;
    try {
      final data = await _client.from('users').select().eq('id', user.id).single();
      return UserModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  // --- CATEGORIES ---

  Future<List<CategoryModel>> getCategories() async {
    try {
      final List<dynamic> data = await _client.from('categories').select();
      return data.map((json) => CategoryModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<CategoryModel> addCategory({
    required String nom,
    required String type,
    required String couleur,
    required String icone,
  }) async {
    final response = await _client.from('categories').insert({
      'nom': nom,
      'type': type,
      'couleur': couleur,
      'icone': icone,
    }).select().single();
    return CategoryModel.fromJson(response);
  }

  // --- INCOMES (REVENUS) ---

  Future<List<IncomeModel>> getIncomes() async {
    final user = currentUser;
    if (user == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('incomes')
          .select('*, categories(*)')
          .eq('userId', user.id)
          .order('date', ascending: false);
      return data.map((json) => IncomeModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addIncome({
    required double montant,
    required String categoryId,
    required DateTime date,
    required String description,
  }) async {
    final user = currentUser;
    if (user == null) return;
    await _client.from('incomes').insert({
      'montant': montant,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'userId': user.id,
    });
  }

  Future<void> deleteIncome(String id) async {
    await _client.from('incomes').delete().eq('id', id);
  }

  // --- EXPENSES (DEPENSES) ---

  Future<List<ExpenseModel>> getExpenses() async {
    final user = currentUser;
    if (user == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('expenses')
          .select('*, categories(*)')
          .eq('userId', user.id)
          .order('date', ascending: false);
      return data.map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addExpense({
    required double montant,
    required String categoryId,
    required DateTime date,
    required String description,
    required String modePaiement,
  }) async {
    final user = currentUser;
    if (user == null) return;
    await _client.from('expenses').insert({
      'montant': montant,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'modePaiement': modePaiement,
      'userId': user.id,
    });
  }

  Future<void> deleteExpense(String id) async {
    await _client.from('expenses').delete().eq('id', id);
  }

  // --- BUDGETS ---

  Future<List<BudgetModel>> getBudgets() async {
    final user = currentUser;
    if (user == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('budgets')
          .select()
          .eq('userId', user.id);
      return data.map((json) => BudgetModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> setBudget({required double montant, required String periode}) async {
    final user = currentUser;
    if (user == null) return;
    
    // Vérifier si un budget existe déjà pour cette période
    final existing = await _client
        .from('budgets')
        .select()
        .eq('userId', user.id)
        .eq('periode', periode);

    if ((existing as List).isNotEmpty) {
      final budgetId = existing.first['id'];
      await _client.from('budgets').update({
        'montant': montant,
      }).eq('id', budgetId);
    } else {
      await _client.from('budgets').insert({
        'montant': montant,
        'periode': periode,
        'userId': user.id,
      });
    }
  }

  // --- NOTIFICATIONS ---

  Future<List<NotificationModel>> getNotifications() async {
    final user = currentUser;
    if (user == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('notifications')
          .select()
          .eq('userId', user.id)
          .order('date', ascending: false);
      return data.map((json) => NotificationModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> markNotificationRead(String id) async {
    await _client.from('notifications').update({'statut': 'read'}).eq('id', id);
  }
}
