import 'package:supabase_flutter/supabase_flutter.dart';
import 'expense_service.dart';
import 'notification_service.dart';
import 'payment_reminder_service.dart';

/// Vérifie l'inactivité et les rappels de paiement, crée des notifications.
class ActivityAlertService {
  final _client = Supabase.instance.client;
  final _expenseService = ExpenseService();
  final _notificationService = NotificationService();
  final _reminderService = PaymentReminderService();

  static const int inactivityDays = 5;

  Future<void> checkAll() async {
    await _checkInactivity();
    await _checkPaymentReminders();
  }

  Future<void> _checkInactivity() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;

    final expenses = await _expenseService.getAll();
    if (expenses.isEmpty) return;

    final lastDate = expenses.first.date;
    final daysSince = DateTime.now().difference(lastDate).inDays;
    if (daysSince < inactivityDays) return;

    final existing = await _client
        .from('notifications')
        .select()
        .eq('userId', uid)
        .like('message', '%aucune dépense%')
        .gte('date', DateTime.now().subtract(const Duration(days: 7)).toIso8601String())
        .limit(1)
        .maybeSingle();

    if (existing != null) return;

    await _notificationService.create(
      message: '📋 Aucune dépense enregistrée depuis $daysSince jours. Pensez à mettre à jour votre suivi !',
    );
  }

  Future<void> _checkPaymentReminders() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return;

    final reminders = await _reminderService.getAll();
    final now = DateTime.now();

    for (final r in reminders) {
      final daysUntil = r.dateEcheance.difference(now).inDays;
      if (daysUntil > 3 || daysUntil < 0) continue;

      final existing = await _client
          .from('notifications')
          .select()
          .eq('userId', uid)
          .like('message', '%${r.libelle}%')
          .gte('date', DateTime(now.year, now.month, now.day).toIso8601String())
          .limit(1)
          .maybeSingle();

      if (existing != null) continue;

      final label = daysUntil == 0
          ? "aujourd'hui"
          : daysUntil == 1
              ? 'demain'
              : 'dans $daysUntil jours';

      await _notificationService.create(
        message: '💳 Rappel : ${r.libelle} (${r.montant.toStringAsFixed(0)} FCFA) échéance $label',
      );
    }
  }
}
