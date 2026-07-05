import 'category_model.dart';

class ExpenseModel {
  final String id;
  final double montant;
  final DateTime date;
  final String? description;
  final String modePaiement; // "Carte", "Espèces", etc.
  final String categoryId;
  final String userId;
  final CategoryModel? category; // Jointure optionnelle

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
      id: json['id'] as String,
      montant: (json['montant'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      modePaiement: json['modePaiement'] as String? ?? 'Carte',
      categoryId: json['categoryId'] as String,
      userId: json['userId'] as String,
      category: json['categories'] != null
          ? CategoryModel.fromJson(json['categories'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'montant': montant,
      'date': date.toIso8601String(),
      'description': description,
      'modePaiement': modePaiement,
      'categoryId': categoryId,
      'userId': userId,
    };
  }
}
