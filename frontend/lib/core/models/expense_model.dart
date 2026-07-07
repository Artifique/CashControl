import '../utils/json_helpers.dart';
import 'category_model.dart';

class ExpenseModel {
  final String id;
  final double montant;
  final DateTime date;
  final String? description;
  final String modePaiement;
  final String categoryId;
  final String userId;
  final CategoryModel? category;

  ExpenseModel({
    required this.id,
    required this.montant,
    required this.date,
    this.description,
    required this.modePaiement,
    required this.categoryId,
    required this.userId,
    this.category,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: JsonHelpers.reqString(json, 'id', 'id'),
      montant: JsonHelpers.reqDouble(json, 'montant', 'montant'),
      date: JsonHelpers.reqDateTime(json, 'date', 'date'),
      description: JsonHelpers.optString(json, 'description', 'description'),
      modePaiement: JsonHelpers.optString(json, 'modePaiement', 'mode_paiement') ?? 'Carte',
      categoryId: JsonHelpers.reqString(json, 'categoryId', 'category_id'),
      userId: JsonHelpers.reqString(json, 'userId', 'user_id'),
      category: json['categories'] != null
          ? (json['categories'] is List
              ? CategoryModel.fromJson((json['categories'] as List).first as Map<String, dynamic>)
              : CategoryModel.fromJson(json['categories'] as Map<String, dynamic>))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'montant': montant,
      'date': date.toIso8601String(),
      'description': description,
      'modePaiement': modePaiement,
      'categoryId': categoryId,
      'userId': userId,
    };
  }
}
