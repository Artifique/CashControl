import '../utils/json_helpers.dart';

class PaymentReminderModel {
  final String id;
  final String libelle;
  final double montant;
  final DateTime dateEcheance;
  final String userId;

  PaymentReminderModel({
    required this.id,
    required this.libelle,
    required this.montant,
    required this.dateEcheance,
    required this.userId,
  });

  factory PaymentReminderModel.fromJson(Map<String, dynamic> json) {
    return PaymentReminderModel(
      id: JsonHelpers.reqString(json, 'id', 'id'),
      libelle: JsonHelpers.reqString(json, 'libelle', 'libelle'),
      montant: JsonHelpers.reqDouble(json, 'montant', 'montant'),
      dateEcheance: JsonHelpers.reqDateTime(json, 'dateEcheance', 'date_echeance'),
      userId: JsonHelpers.reqString(json, 'userId', 'user_id'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'libelle': libelle,
      'montant': montant,
      'dateEcheance': dateEcheance.toIso8601String(),
      'userId': userId,
    };
  }

  bool get isOverdue => dateEcheance.isBefore(DateTime.now());
  bool get isDueSoon {
    final diff = dateEcheance.difference(DateTime.now()).inDays;
    return diff >= 0 && diff <= 3;
  }
}
