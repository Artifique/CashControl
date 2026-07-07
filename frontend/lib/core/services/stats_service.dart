import '../models/income_model.dart';
import '../models/expense_model.dart';
import 'income_service.dart';
import 'expense_service.dart';

class StatsService {
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();

  /// Totaux revenus/dépenses par mois sur les [months] derniers mois.
  Future<List<Map<String, dynamic>>> getMonthlyComparison(int months) async {
    final now = DateTime.now();
    final results = <Map<String, dynamic>>[];

    for (int i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final year = date.year;
      final month = date.month;

      final incomes = await _incomeService.getByMonth(year, month);
      final expenses = await _expenseService.getByMonth(year, month);

      final incomeTotal = incomes.fold<double>(0, (s, e) => s + e.montant);
      final expenseTotal = expenses.fold<double>(0, (s, e) => s + e.montant);

      results.add({
        'year': year,
        'month': month,
        'label': '${_monthShort(month)} $year',
        'incomes': incomeTotal,
        'expenses': expenseTotal,
        'balance': incomeTotal - expenseTotal,
      });
    }
    return results;
  }

  /// Évolution du solde cumulé mois par mois.
  Future<List<Map<String, dynamic>>> getBalanceEvolution(int months) async {
    final monthly = await getMonthlyComparison(months);
    double cumulative = 0;
    return monthly.map((m) {
      cumulative += m['balance'] as double;
      return {
        'label': m['label'],
        'balance': cumulative,
      };
    }).toList();
  }

  Future<Map<String, double>> getCategoryBreakdown(int year, int month) async {
    return _expenseService.getGroupedByCategory(year, month);
  }

  String _monthShort(int month) {
    const names = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return names[month - 1];
  }
}
