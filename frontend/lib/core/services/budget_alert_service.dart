import 'package:supabase_flutter/supabase_flutter.dart';
import 'notification_service.dart';
import 'budget_service.dart';
import 'expense_service.dart';

/// Types d'alertes budget possibles
enum BudgetAlertLevel {
  approaching, // 80%
  exceeded,    // 100%
}

class BudgetAlertResult {
  final BudgetAlertLevel level;
  final String periode;
  final double spent;
  final double budget;
  final double percentage;

  const BudgetAlertResult({
    required this.level,
    required this.periode,
    required this.spent,
    required this.budget,
    required this.percentage,
  });
}

/// Service de vérification des budgets et création des alertes
class BudgetAlertService {
  final _client = Supabase.instance.client;
  final _budgetService = BudgetService();
  final _expenseService = ExpenseService();
  final _notificationService = NotificationService();

  String? get _userId => _client.auth.currentUser?.id;

  static final Map<String, String> _periodLabels = {
    'daily': 'quotidien',
    'weekly': 'hebdomadaire',
    'monthly': 'mensuel',
    'yearly': 'annuel',
  };

  /// Vérifie tous les budgets et crée les notifications si nécessaire
  /// Retourne la liste des alertes détectées
  Future<List<BudgetAlertResult>> checkAndNotify() async {
    final uid = _userId;
    if (uid == null) return [];

    final budgets = await _budgetService.getAllAsMap();
    final now = DateTime.now();
    final alerts = <BudgetAlertResult>[];

    for (final entry in budgets.entries) {
      final periode = entry.key;
      final budgetAmount = entry.value;
      if (budgetAmount <= 0) continue;

      final (from, to) = _getRange(periode, now);
      final spent = await _expenseService.getTotalForPeriod(from, to);
      final percentage = (spent / budgetAmount) * 100;

      BudgetAlertLevel? level;
      if (percentage >= 100) {
        level = BudgetAlertLevel.exceeded;
      } else if (percentage >= 80) {
        level = BudgetAlertLevel.approaching;
      }

      if (level != null) {
        alerts.add(BudgetAlertResult(
          level: level,
          periode: periode,
          spent: spent,
          budget: budgetAmount,
          percentage: percentage,
        ));

        // Crée la notification en base si pas déjà présente pour cette période
        await _createNotificationIfNeeded(
          level: level,
          periode: periode,
          spent: spent,
          budget: budgetAmount,
          percentage: percentage,
          userId: uid,
          now: now,
        );
      }
    }

    return alerts;
  }

  Future<void> _createNotificationIfNeeded({
    required BudgetAlertLevel level,
    required String periode,
    required double spent,
    required double budget,
    required double percentage,
    required String userId,
    required DateTime now,
  }) async {
    final label = _periodLabels[periode] ?? periode;
    final periodKey = _getPeriodKey(periode, now);

    // Vérifie si une alerte similaire existe déjà pour cette période
    try {
      final existing = await _client
          .from('notifications')
          .select()
          .eq('userId', userId)
          .like('message', '%budget $label%')
          .gte('date', periodKey)
          .limit(1)
          .maybeSingle();

      if (existing != null) return; // Déjà notifié
    } catch (_) {}

    String message;
    if (level == BudgetAlertLevel.exceeded) {
      message =
          '🚨 Budget $label dépassé ! Vous avez dépensé ${_fmt(spent)} FCFA sur ${_fmt(budget)} FCFA (${percentage.toStringAsFixed(0)}%).';
    } else {
      message =
          '⚠️ Attention ! Vous approchez de votre budget $label. ${_fmt(spent)} FCFA dépensés sur ${_fmt(budget)} FCFA (${percentage.toStringAsFixed(0)}%).';
    }

    await _notificationService.create(message: message);
  }

  String _getPeriodKey(String periode, DateTime now) {
    switch (periode) {
      case 'daily':
        return DateTime(now.year, now.month, now.day).toIso8601String();
      case 'weekly':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return DateTime(weekStart.year, weekStart.month, weekStart.day)
            .toIso8601String();
      case 'monthly':
        return DateTime(now.year, now.month, 1).toIso8601String();
      case 'yearly':
        return DateTime(now.year, 1, 1).toIso8601String();
      default:
        return DateTime(now.year, now.month, 1).toIso8601String();
    }
  }

  (DateTime, DateTime) _getRange(String periode, DateTime now) {
    switch (periode) {
      case 'daily':
        final from = DateTime(now.year, now.month, now.day);
        final to = from.add(const Duration(days: 1));
        return (from, to);
      case 'weekly':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final from = DateTime(weekStart.year, weekStart.month, weekStart.day);
        final to = from.add(const Duration(days: 7));
        return (from, to);
      case 'monthly':
        final from = DateTime(now.year, now.month, 1);
        final to = DateTime(now.year, now.month + 1, 1);
        return (from, to);
      case 'yearly':
        final from = DateTime(now.year, 1, 1);
        final to = DateTime(now.year + 1, 1, 1);
        return (from, to);
      default:
        final from = DateTime(now.year, now.month, 1);
        final to = DateTime(now.year, now.month + 1, 1);
        return (from, to);
    }
  }

  String _fmt(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k';
    }
    return amount.toStringAsFixed(0);
  }
}
