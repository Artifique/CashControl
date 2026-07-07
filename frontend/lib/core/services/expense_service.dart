import '../models/expense_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class ExpenseService with SupabaseCrudMixin {
  static const _table = 'expenses';
  static const _selectWithCategory = '*, categories(*)';

  Future<List<ExpenseModel>> getAll() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des dépenses');
  }

  Future<ExpenseModel?> getById(String id) async {
    final uid = requireUserId();
    return runQuery(() async {
      final data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('id', id)
          .eq('userId', uid)
          .maybeSingle();
      if (data == null) return null;
      return ExpenseModel.fromJson(data);
    }, 'Chargement de la dépense');
  }

  Future<List<ExpenseModel>> getByMonth(int year, int month) async {
    final uid = requireUserId();
    return runQuery(() async {
      final from = DateTime(year, month, 1).toIso8601String();
      final to = DateTime(year, month + 1, 1).toIso8601String();
      final List<dynamic> data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('userId', uid)
          .gte('date', from)
          .lt('date', to)
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des dépenses du mois');
  }

  Future<List<ExpenseModel>> getForPeriod(DateTime from, DateTime to) async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('userId', uid)
          .gte('date', from.toIso8601String())
          .lt('date', to.toIso8601String())
          .order('date', ascending: false);
      return data
          .map((json) => ExpenseModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des dépenses de la période');
  }

  Future<ExpenseModel> create({
    required double montant,
    required String categoryId,
    required DateTime date,
    required String modePaiement,
    String description = '',
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client.from(_table).insert({
        'montant': montant,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'description': description,
        'modePaiement': modePaiement,
        'userId': uid,
      }).select(_selectWithCategory).single();
      return ExpenseModel.fromJson(response);
    }, 'Création de la dépense');
  }

  Future<ExpenseModel> update({
    required String id,
    double? montant,
    String? categoryId,
    DateTime? date,
    String? description,
    String? modePaiement,
  }) async {
    final uid = requireUserId();
    final payload = <String, dynamic>{};
    if (montant != null) payload['montant'] = montant;
    if (categoryId != null) payload['categoryId'] = categoryId;
    if (date != null) payload['date'] = date.toIso8601String();
    if (description != null) payload['description'] = description;
    if (modePaiement != null) payload['modePaiement'] = modePaiement;

    if (payload.isEmpty) {
      final existing = await getById(id);
      if (existing == null) {
        throw const ServiceException('Dépense introuvable');
      }
      return existing;
    }

    return runQuery(() async {
      final response = await client
          .from(_table)
          .update(payload)
          .eq('id', id)
          .eq('userId', uid)
          .select(_selectWithCategory)
          .single();
      return ExpenseModel.fromJson(response);
    }, 'Mise à jour de la dépense');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    await runQuery(() async {
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression de la dépense');
  }

  Future<double> getTotalForPeriod(DateTime from, DateTime to) async {
    final expenses = await getForPeriod(from, to);
    return expenses.fold<double>(0.0, (sum, exp) => sum + exp.montant);
  }

  Future<Map<String, double>> getGroupedByCategory(int year, int month) async {
    final expenses = await getByMonth(year, month);
    final Map<String, double> grouped = {};
    for (final exp in expenses) {
      final cat = exp.category?.nom ?? 'Autre';
      grouped[cat] = (grouped[cat] ?? 0.0) + exp.montant;
    }
    return grouped;
  }
}
