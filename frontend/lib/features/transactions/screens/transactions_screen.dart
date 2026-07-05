import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/income_service.dart';
import '../../../core/services/expense_service.dart';
import '../../../core/models/income_model.dart';
import '../../../core/models/expense_model.dart';
import 'add_transaction_screen.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();

  bool _isLoading = true;
  String _filterType = 'all';
  String _searchQuery = '';
  List<Map<String, dynamic>> _allTransactions = [];
  List<Map<String, dynamic>> _filteredTransactions = [];

  final _currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);

    try {
      final List<IncomeModel> incomes = await _incomeService.getAll();
      final List<ExpenseModel> expenses = await _expenseService.getAll();

      final temp = <Map<String, dynamic>>[
        ...incomes.map((inc) => {
          'id': inc.id,
          'type': 'income',
          'montant': inc.montant,
          'date': inc.date,
          'description': inc.description ?? 'Revenu',
          'category': inc.category?.nom ?? 'Salaire',
          'color': inc.category?.couleur ?? '#10B981',
        }),
        ...expenses.map((exp) => {
          'id': exp.id,
          'type': 'expense',
          'montant': exp.montant,
          'date': exp.date,
          'description': exp.description ?? 'Dépense',
          'category': exp.category?.nom ?? 'Autre',
          'color': exp.category?.couleur ?? '#EF4444',
          'modePaiement': exp.modePaiement,
        }),
      ];

      temp.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
      _allTransactions = temp;
      _applyFilters();
    } catch (_) {} finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    List<Map<String, dynamic>> temp = List.from(_allTransactions);
    if (_filterType != 'all') {
      temp = temp.where((item) => item['type'] == _filterType).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      temp = temp.where((item) =>
        (item['description'] as String).toLowerCase().contains(q) ||
        (item['category'] as String).toLowerCase().contains(q)).toList();
    }
    setState(() => _filteredTransactions = temp);
  }

  void _deleteTransaction(String id, String type) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer l'opération"),
        content: const Text("Êtes-vous sûr de vouloir supprimer cette opération ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: AppColors.expense), child: const Text("Supprimer")),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _isLoading = true);
      type == 'income'
          ? await _incomeService.delete(id)
          : await _expenseService.delete(id);
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 90),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Opérations", style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),

            // Recherche
            TextField(
              onChanged: (val) { _searchQuery = val; _applyFilters(); },
              decoration: InputDecoration(
                hintText: "Rechercher...",
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { setState(() => _searchQuery = ''); _applyFilters(); })
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            // Filtres
            Row(children: [
              _filterChip('all', 'Tout', Icons.list_rounded),
              const SizedBox(width: 8),
              _filterChip('income', 'Revenus', Icons.trending_up_rounded),
              const SizedBox(width: 8),
              _filterChip('expense', 'Dépenses', Icons.trending_down_rounded),
            ]),
            const SizedBox(height: 20),

            // Liste
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _filteredTransactions.isEmpty
                      ? const Center(child: Text("Aucune transaction trouvée.", style: TextStyle(color: AppColors.textSecondaryDark)))
                      : RefreshIndicator(
                          onRefresh: _loadTransactions,
                          color: AppColors.primary,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: _filteredTransactions.length,
                            itemBuilder: (context, index) {
                              final op = _filteredTransactions[index];
                              final isIncome = op['type'] == 'income';
                              final color = Color(int.parse(op['color'].replaceFirst('#', '0xff')));

                              return Dismissible(
                                key: Key(op['id']),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  decoration: BoxDecoration(color: AppColors.expense.withOpacity(0.8), borderRadius: BorderRadius.circular(16)),
                                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                                ),
                                confirmDismiss: (_) async { _deleteTransaction(op['id'], op['type']); return false; },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkCard : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
                                  ),
                                  child: Row(children: [
                                    Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color, size: 20)),
                                    const SizedBox(width: 16),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(op['description'], style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                                      const SizedBox(height: 4),
                                      Text("${op['category']}${!isIncome ? ' • ${op['modePaiement']}' : ''}", style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryDark)),
                                    ])),
                                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                      Text("${isIncome ? '+' : '-'} ${_currencyFormat.format(op['montant'])}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isIncome ? AppColors.income : AppColors.expense)),
                                      const SizedBox(height: 4),
                                      Text(DateFormat('dd MMM yyyy', 'fr_FR').format(op['date']), style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryDark)),
                                    ]),
                                  ]),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _filterChip(String type, String label, IconData icon) {
    final isSelected = _filterType == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.primary),
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) { if (selected) { setState(() => _filterType = type); _applyFilters(); } },
      selectedColor: AppColors.primary,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? Colors.transparent : (isDark ? AppColors.darkBorder : AppColors.lightBorder))),
    );
  }
}
