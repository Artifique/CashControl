import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/income_model.dart';

class IncomeService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<IncomeModel>> getAll() async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('incomes')
          .select('*, categories(*)')
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => IncomeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<IncomeModel>> getByMonth(int year, int month) async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final from = DateTime(year, month, 1).toIso8601String();
      final to = DateTime(year, month + 1, 1).toIso8601String();
      final List<dynamic> data = await _client
          .from('incomes')
          .select('*, categories(*)')
          .eq('userId', uid)
          .gte('date', from)
          .lt('date', to)
          .order('date', ascending: false);
      return data
          .map((json) => IncomeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<IncomeModel> create({
    required double montant,
    required String categoryId,
    required DateTime date,
    String description = '',
  }) async {
    final uid = _userId;
    if (uid == null) throw Exception('Utilisateur non authentifié');

    final response = await _client.from('incomes').insert({
      'montant': montant,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'description': description,
      'userId': uid,
    }).select('*, categories(*)').single();
    return IncomeModel.fromJson(response);
  }

  Future<void> update({
    required String id,
    double? montant,
    String? categoryId,
    DateTime? date,
    String? description,
  }) async {
    final payload = <String, dynamic>{};
    if (montant != null) payload['montant'] = montant;
    if (categoryId != null) payload['categoryId'] = categoryId;
    if (date != null) payload['date'] = date.toIso8601String();
    if (description != null) payload['description'] = description;

    if (payload.isNotEmpty) {
      await _client.from('incomes').update(payload).eq('id', id);
    }
  }

  Future<void> delete(String id) async {
    await _client.from('incomes').delete().eq('id', id);
  }

  Future<double> getTotalForMonth(int year, int month) async {
    final incomes = await getByMonth(year, month);
    return incomes.fold<double>(0.0, (sum, inc) => sum + inc.montant);
  }
}
