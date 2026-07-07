import '../utils/json_helpers.dart';

class BudgetModel {
  final String id;
  final double montant;
  final String periode;
  final String userId;

  BudgetModel({
    required this.id,
    required this.montant,
    required this.periode,
    required this.userId,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: JsonHelpers.reqString(json, 'id', 'id'),
      montant: JsonHelpers.reqDouble(json, 'montant', 'montant'),
      periode: JsonHelpers.reqString(json, 'periode', 'periode'),
      userId: JsonHelpers.reqString(json, 'userId', 'user_id'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'montant': montant,
      'periode': periode,
      'userId': userId,
    };
  }
}
