import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/budget_service.dart';
import '../../../core/services/expense_service.dart';
import 'package:intl/intl.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final _budgetService = BudgetService();
  final _expenseService = ExpenseService();

  bool _isLoading = true;
  double _monthlyExpenses = 0.0;
  double _weeklyExpenses = 0.0;
  double _dailyExpenses = 0.0;
  double _yearlyExpenses = 0.0;
  Map<String, double> _budgets = {'daily': 0.0, 'weekly': 0.0, 'monthly': 0.0, 'yearly': 0.0};

  final _currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');

  @override
  void initState() {
    super.initState();
    _loadBudgetData();
  }

  Future<void> _loadBudgetData() async {
    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();

      // Récupération via services dédiés
      final budgetMap = await _budgetService.getAllAsMap();

      final today = DateTime(now.year, now.month, now.day);
      final weekAgo = now.subtract(const Duration(days: 7));
      final monthStart = DateTime(now.year, now.month, 1);
      final yearStart = DateTime(now.year, 1, 1);

      final dailyTotal = await _expenseService.getTotalForPeriod(today, today.add(const Duration(days: 1)));
      final weeklyTotal = await _expenseService.getTotalForPeriod(weekAgo, now);
      final monthlyTotal = await _expenseService.getTotalForPeriod(monthStart, now);
      final yearlyTotal = await _expenseService.getTotalForPeriod(yearStart, now);

      setState(() {
        _budgets = budgetMap;
        _dailyExpenses = dailyTotal;
        _weeklyExpenses = weeklyTotal;
        _monthlyExpenses = monthlyTotal;
        _yearlyExpenses = yearlyTotal;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _editBudget(String period) async {
    final controller = TextEditingController(text: (_budgets[period] ?? 0.0) > 0 ? _budgets[period].toString() : '');
    final name = {'daily': 'journalier', 'weekly': 'hebdomadaire', 'monthly': 'mensuel', 'yearly': 'annuel'}[period] ?? period;
    final hasBudget = (_budgets[period] ?? 0.0) > 0;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Budget $name"),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: "Montant en FCFA", suffixText: "FCFA"),
        ),
        actions: [
          if (hasBudget)
            TextButton(
              onPressed: () => Navigator.pop(context, 'delete'),
              style: TextButton.styleFrom(foregroundColor: AppColors.expense),
              child: const Text("Supprimer"),
            ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("Valider"),
          ),
        ],
      ),
    );

    if (result == null) return;

    setState(() => _isLoading = true);
    try {
      if (result == 'delete') {
        await _budgetService.deleteByPeriod(period);
      } else {
        final amount = double.tryParse(result);
        if (amount == null || amount < 0) {
          throw Exception('Montant invalide');
        }
        await _budgetService.upsert(montant: amount, periode: period);
      }
      await _loadBudgetData();
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.expense),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Vos Budgets", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text("Contrôlez vos dépenses et évitez les dépassements", style: TextStyle(color: AppColors.textSecondaryDark)),
              const SizedBox(height: 30),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : RefreshIndicator(
                        onRefresh: _loadBudgetData,
                        color: AppColors.primary,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            _buildBudgetCard("Budget Journalier", "daily", _dailyExpenses, _budgets['daily']!, isDark),
                            const SizedBox(height: 20),
                            _buildBudgetCard("Budget Hebdomadaire", "weekly", _weeklyExpenses, _budgets['weekly']!, isDark),
                            const SizedBox(height: 20),
                            _buildBudgetCard("Budget Mensuel", "monthly", _monthlyExpenses, _budgets['monthly']!, isDark),
                            const SizedBox(height: 20),
                            _buildBudgetCard("Budget Annuel", "yearly", _yearlyExpenses, _budgets['yearly']!, isDark),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetCard(String title, String period, double spent, double budget, bool isDark) {
    final pct = budget > 0 ? (spent / budget) : 0.0;
    final isOver = spent > budget && budget > 0;
    final isWarn = pct >= 0.8 && pct <= 1.0 && budget > 0;
    final progressColor = isOver ? AppColors.expense : isWarn ? AppColors.warning : AppColors.income;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            IconButton(icon: const Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 26), onPressed: () => _editBudget(period)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Dépensé", style: TextStyle(fontSize: 12, color: AppColors.textSecondaryDark)),
              const SizedBox(height: 4),
              Text(_currencyFormat.format(spent), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isOver ? AppColors.expense : (isDark ? Colors.white : Colors.black))),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text("Limite", style: TextStyle(fontSize: 12, color: AppColors.textSecondaryDark)),
              const SizedBox(height: 4),
              Text(budget > 0 ? _currencyFormat.format(budget) : "Non défini", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
            ]),
          ]),
          if (budget > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Restant : ${_currencyFormat.format((budget - spent) > 0 ? budget - spent : 0)}',
              style: TextStyle(fontSize: 12, color: isOver ? AppColors.expense : AppColors.income, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: budget > 0 ? (pct > 1.0 ? 1.0 : pct) : 0.0,
              minHeight: 12,
              backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5),
              color: progressColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(budget > 0 ? "${(pct * 100).toStringAsFixed(0)}% consommé" : "Aucune limite définie", style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
            if (isOver)
              const Row(children: [Icon(Icons.warning_amber_rounded, color: AppColors.expense, size: 16), SizedBox(width: 4), Text("Dépassé !", style: TextStyle(color: AppColors.expense, fontSize: 12, fontWeight: FontWeight.bold))])
            else if (isWarn)
              const Row(children: [Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 16), SizedBox(width: 4), Text("80% atteint", style: TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.bold))])
            else if (budget > 0)
              Row(children: [const Icon(Icons.check_circle_outline_rounded, color: AppColors.income, size: 16), const SizedBox(width: 4), Text("Sous contrôle", style: TextStyle(color: AppColors.income, fontSize: 12, fontWeight: FontWeight.bold))]),
          ]),
        ],
      ),
    );
  }
}
