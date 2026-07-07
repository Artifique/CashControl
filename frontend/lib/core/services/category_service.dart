import '../models/category_model.dart';
import '../utils/service_exception.dart';
import 'supabase_crud_mixin.dart';

class CategoryService with SupabaseCrudMixin {
  static const _table = 'categories';

  Future<List<CategoryModel>> getAllForUser() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .or('userId.is.null,userId.eq.$uid')
          .order('nom');
      return data
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des catégories');
  }

  Future<List<CategoryModel>> getByType(String type) async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .eq('type', type)
          .or('userId.is.null,userId.eq.$uid')
          .order('nom');
      return data
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des catégories par type');
  }

  Future<CategoryModel?> getById(String id) async {
    return runQuery(() async {
      final data = await client.from(_table).select().eq('id', id).maybeSingle();
      if (data == null) return null;
      return CategoryModel.fromJson(data);
    }, 'Chargement de la catégorie');
  }

  Future<CategoryModel> create({
    required String nom,
    required String type,
    required String couleur,
    required String icone,
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client.from(_table).insert({
        'nom': nom,
        'type': type,
        'couleur': couleur,
        'icone': icone,
        'userId': uid,
      }).select().single();
      return CategoryModel.fromJson(response);
    }, 'Création de la catégorie');
  }

  Future<CategoryModel> update({
    required String id,
    String? nom,
    String? couleur,
    String? icone,
  }) async {
    final uid = requireUserId();
    final category = await getById(id);
    if (category == null) throw const ServiceException('Catégorie introuvable');
    if (category.isSystem) {
      throw const ServiceException('Les catégories système ne peuvent pas être modifiées');
    }
    if (category.userId != uid) {
      throw const ServiceException('Vous ne pouvez modifier que vos catégories');
    }

    final payload = <String, dynamic>{};
    if (nom != null) payload['nom'] = nom;
    if (couleur != null) payload['couleur'] = couleur;
    if (icone != null) payload['icone'] = icone;

    if (payload.isEmpty) return category;

    return runQuery(() async {
      final response = await client
          .from(_table)
          .update(payload)
          .eq('id', id)
          .eq('userId', uid)
          .select()
          .single();
      return CategoryModel.fromJson(response);
    }, 'Mise à jour de la catégorie');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    final category = await getById(id);
    if (category == null) throw const ServiceException('Catégorie introuvable');
    if (category.isSystem) {
      throw const ServiceException('Les catégories système ne peuvent pas être supprimées');
    }
    if (category.userId != uid) {
      throw const ServiceException('Vous ne pouvez supprimer que vos catégories');
    }

    await runQuery(() async {
      final incomes = await client.from('incomes').select('id').eq('categoryId', id).limit(1);
      final expenses = await client.from('expenses').select('id').eq('categoryId', id).limit(1);
      if ((incomes as List).isNotEmpty || (expenses as List).isNotEmpty) {
        throw const ServiceException('Impossible de supprimer : des opérations utilisent cette catégorie');
      }
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression de la catégorie');
  }
}
