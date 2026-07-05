class BudgetModel {
  final String id;
  final double montant;
  final String periode; // 'daily', 'weekly', 'monthly', 'yearly'
  final String userId;

  BudgetModel({
    required this.id,
    required this.montant,
    required this.periode,
    required this.userId,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as String,
      montant: (json['montant'] as num).toDouble(),
      periode: json['periode'] as String,
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'montant': montant,
      'periode': periode,
      'userId': userId,
    };
  }
}
