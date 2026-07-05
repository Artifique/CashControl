import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/budget_model.dart';

class BudgetService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<BudgetModel>> getAll() async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('budgets')
          .select()
          .eq('userId', uid);
      return data
          .map((json) => BudgetModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<BudgetModel?> getByPeriod(String periode) async {
    final uid = _userId;
    if (uid == null) return null;
    try {
      final data = await _client
          .from('budgets')
          .select()
          .eq('userId', uid)
          .eq('periode', periode)
          .maybeSingle();
      if (data == null) return null;
      return BudgetModel.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  /// Crée ou met à jour un budget pour une période donnée (upsert)
  Future<void> upsert({
    required double montant,
    required String periode,
  }) async {
    final uid = _userId;
    if (uid == null) throw Exception('Utilisateur non authentifié');

    final existing = await getByPeriod(periode);
    if (existing != null) {
      await _client
          .from('budgets')
          .update({'montant': montant})
          .eq('id', existing.id);
    } else {
      await _client.from('budgets').insert({
        'montant': montant,
        'periode': periode,
        'userId': uid,
      });
    }
  }

  Future<void> delete(String id) async {
    await _client.from('budgets').delete().eq('id', id);
  }

  /// Retourne un Map {periode: montant} pour toutes les périodes
  Future<Map<String, double>> getAllAsMap() async {
    final budgets = await getAll();
    final Map<String, double> map = {
      'daily': 0.0,
      'weekly': 0.0,
      'monthly': 0.0,
      'yearly': 0.0,
    };
    for (var b in budgets) {
      map[b.periode] = b.montant;
    }
    return map;
  }
}
