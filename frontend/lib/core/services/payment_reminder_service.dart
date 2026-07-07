import '../models/payment_reminder_model.dart';
import 'supabase_crud_mixin.dart';

class PaymentReminderService with SupabaseCrudMixin {
  static const _table = 'payment_reminders';

  Future<List<PaymentReminderModel>> getAll() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .eq('userId', uid)
          .order('dateEcheance', ascending: true);
      return data
          .map((json) => PaymentReminderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des rappels');
  }

  Future<PaymentReminderModel> create({
    required String libelle,
    required double montant,
    required DateTime dateEcheance,
  }) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client.from(_table).insert({
        'libelle': libelle,
        'montant': montant,
        'dateEcheance': dateEcheance.toIso8601String(),
        'userId': uid,
      }).select().single();
      return PaymentReminderModel.fromJson(response);
    }, 'Création du rappel');
  }

  Future<PaymentReminderModel> update({
    required String id,
    String? libelle,
    double? montant,
    DateTime? dateEcheance,
  }) async {
    final uid = requireUserId();
    final payload = <String, dynamic>{};
    if (libelle != null) payload['libelle'] = libelle;
    if (montant != null) payload['montant'] = montant;
    if (dateEcheance != null) payload['dateEcheance'] = dateEcheance.toIso8601String();

    return runQuery(() async {
      final response = await client
          .from(_table)
          .update(payload)
          .eq('id', id)
          .eq('userId', uid)
          .select()
          .single();
      return PaymentReminderModel.fromJson(response);
    }, 'Mise à jour du rappel');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    await runQuery(() async {
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression du rappel');
  }
}
