import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';

class CategoryService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<CategoryModel>> getAll() async {
    try {
      final List<dynamic> data = await _client
          .from('categories')
          .select()
          .order('nom');
      return data
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<CategoryModel>> getByType(String type) async {
    try {
      final List<dynamic> data = await _client
          .from('categories')
          .select()
          .eq('type', type)
          .order('nom');
      return data
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<CategoryModel> create({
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

  Future<void> update({
    required String id,
    String? nom,
    String? couleur,
    String? icone,
  }) async {
    final payload = <String, dynamic>{};
    if (nom != null) payload['nom'] = nom;
    if (couleur != null) payload['couleur'] = couleur;
    if (icone != null) payload['icone'] = icone;

    if (payload.isNotEmpty) {
      await _client.from('categories').update(payload).eq('id', id);
    }
  }

  Future<void> delete(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }
}
