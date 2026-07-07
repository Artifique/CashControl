import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/budget_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class BudgetService with SupabaseCrudMixin {
  static const _table = 'budgets';

  Future<List<BudgetModel>> getAll() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .eq('userId', uid);
      return data
          .map((json) => BudgetModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des budgets');
  }

  Future<BudgetModel?> getById(String id) async {
    final uid = requireUserId();
    return runQuery(() async {
      final data = await client
          .from(_table)
          .select()
          .eq('id', id)
          .eq('userId', uid)
          .maybeSingle();
      if (data == null) return null;
      return BudgetModel.fromJson(data);
    }, 'Chargement du budget');
  }

  Future<BudgetModel?> getByPeriod(String periode) async {
    final uid = requireUserId();
    return runQuery(() async {
      final data = await client
          .from(_table)
          .select()
          .eq('userId', uid)
          .eq('periode', periode)
          .maybeSingle();
      if (data == null) return null;
      return BudgetModel.fromJson(data);
    }, 'Chargement du budget par période');
  }

  Future<BudgetModel> upsert({
    required double montant,
    required String periode,
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      try {
        final response = await client.from(_table).upsert({
          'montant': montant,
          'periode': periode,
          'userId': uid,
        }, onConflict: 'userId,periode').select().single();
        return BudgetModel.fromJson(response);
      } on PostgrestException {
        final existing = await getByPeriod(periode);
        if (existing != null) {
          return update(id: existing.id, montant: montant);
        }
        final response = await client.from(_table).insert({
          'montant': montant,
          'periode': periode,
          'userId': uid,
        }).select().single();
        return BudgetModel.fromJson(response);
      }
    }, 'Enregistrement du budget');
  }

  Future<BudgetModel> update({
    required String id,
    required double montant,
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client
          .from(_table)
          .update({'montant': montant})
          .eq('id', id)
          .eq('userId', uid)
          .select()
          .single();
      return BudgetModel.fromJson(response);
    }, 'Mise à jour du budget');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    await runQuery(() async {
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression du budget');
  }

  Future<void> deleteByPeriod(String periode) async {
    final budget = await getByPeriod(periode);
    if (budget != null) {
      await delete(budget.id);
    }
  }

  Future<Map<String, double>> getAllAsMap() async {
    final budgets = await getAll();
    final Map<String, double> map = {
      'daily': 0.0,
      'weekly': 0.0,
      'monthly': 0.0,
      'yearly': 0.0,
    };
    for (final b in budgets) {
      map[b.periode] = b.montant;
    }
    return map;
  }
}
