import '../models/income_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class IncomeService with SupabaseCrudMixin {
  static const _table = 'incomes';
  static const _selectWithCategory = '*, categories(*)';

  Future<List<IncomeModel>> getAll() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => IncomeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des revenus');
  }

  Future<IncomeModel?> getById(String id) async {
    final uid = requireUserId();
    return runQuery(() async {
      final data = await client
          .from(_table)
          .select(_selectWithCategory)
          .eq('id', id)
          .eq('userId', uid)
          .maybeSingle();
      if (data == null) return null;
      return IncomeModel.fromJson(data);
    }, 'Chargement du revenu');
  }

  Future<List<IncomeModel>> getByMonth(int year, int month) async {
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
          .map((json) => IncomeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des revenus du mois');
  }

  Future<IncomeModel> create({
    required double montant,
    required String categoryId,
    required DateTime date,
    String description = '',
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client.from(_table).insert({
        'montant': montant,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'description': description,
        'userId': uid,
      }).select(_selectWithCategory).single();
      return IncomeModel.fromJson(response);
    }, 'Création du revenu');
  }

  Future<IncomeModel> update({
    required String id,
    double? montant,
    String? categoryId,
    DateTime? date,
    String? description,
  }) async {
    final uid = requireUserId();
    final payload = <String, dynamic>{};
    if (montant != null) payload['montant'] = montant;
    if (categoryId != null) payload['categoryId'] = categoryId;
    if (date != null) payload['date'] = date.toIso8601String();
    if (description != null) payload['description'] = description;

    if (payload.isEmpty) {
      final existing = await getById(id);
      if (existing == null) {
        throw const ServiceException('Revenu introuvable');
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
      return IncomeModel.fromJson(response);
    }, 'Mise à jour du revenu');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    await runQuery(() async {
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression du revenu');
  }

  Future<double> getTotalForMonth(int year, int month) async {
    final incomes = await getByMonth(year, month);
    return incomes.fold<double>(0.0, (sum, inc) => sum + inc.montant);
  }
}
