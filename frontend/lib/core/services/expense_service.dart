import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense_model.dart';

class ExpenseService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<ExpenseModel>> getAll() async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('expenses')
          .select('*, categories(*)')
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ExpenseModel>> getByMonth(int year, int month) async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final from = DateTime(year, month, 1).toIso8601String();
      final to = DateTime(year, month + 1, 1).toIso8601String();
      final List<dynamic> data = await _client
          .from('expenses')
          .select('*, categories(*)')
          .eq('userId', uid)
          .gte('date', from)
          .lt('date', to)
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ExpenseModel>> getForPeriod(DateTime from, DateTime to) async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('expenses')
          .select('*, categories(*)')
          .eq('userId', uid)
          .gte('date', from.toIso8601String())
          .lt('date', to.toIso8601String())
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<ExpenseModel> create({
    required double montant,
    required String categoryId,
    required DateTime date,
    required String modePaiement,
    String description = '',
  }) async {
    final uid = _userId;
    if (uid == null) throw Exception('Utilisateur non authentifié');

    final response = await _client.from('expenses').insert({
      'montant': montant,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'modePaiement': modePaiement,
      'userId': uid,
    }).select('*, categories(*)').single();
    return ExpenseModel.fromJson(response);
  }

  Future<void> update({
    required String id,
    double? montant,
    String? categoryId,
    DateTime? date,
    String? description,
    String? modePaiement,
  }) async {
    final payload = <String, dynamic>{};
    if (montant != null) payload['montant'] = montant;
    if (categoryId != null) payload['categoryId'] = categoryId;
    if (date != null) payload['date'] = date.toIso8601String();
    if (description != null) payload['description'] = description;
    if (modePaiement != null) payload['modePaiement'] = modePaiement;

    if (payload.isNotEmpty) {
      await _client.from('expenses').update(payload).eq('id', id);
    }
  }

  Future<void> delete(String id) async {
    await _client.from('expenses').delete().eq('id', id);
  }

  Future<double> getTotalForPeriod(DateTime from, DateTime to) async {
    final expenses = await getForPeriod(from, to);
    return expenses.fold<double>(0.0, (sum, exp) => sum + exp.montant);
  }

  /// Retourne un Map {categoryName: totalAmount} pour un mois donné
  Future<Map<String, double>> getGroupedByCategory(int year, int month) async {
    final expenses = await getByMonth(year, month);
    final Map<String, double> grouped = {};
    for (var exp in expenses) {
      final cat = exp.category?.nom ?? 'Autre';
      grouped[cat] = (grouped[cat] ?? 0.0) + exp.montant;
    }
    return grouped;
  }
}
