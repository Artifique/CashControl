import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/income_service.dart';
import '../../../core/services/expense_service.dart';
import '../../../core/services/category_service.dart';
import '../../../core/models/income_model.dart';
import '../../../core/models/expense_model.dart';
import '../../../core/models/category_model.dart';
import 'package:intl/intl.dart';
import 'add_transaction_screen.dart';
import '../../../shared/widgets/success_dialog.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();
  final _categoryService = CategoryService();

  bool _isLoading = true;
  String _filterType = 'all';
  String _searchQuery = '';
  DateTime? _dateFrom;
  DateTime? _dateTo;
  double? _minAmount;
  double? _maxAmount;
  String? _categoryFilter;
  List<CategoryModel> _categories = [];
  List<Map<String, dynamic>> _allTransactions = [];
  List<Map<String, dynamic>> _filteredTransactions = [];

  final _currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadTransactions();
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _categoryService.getAllForUser();
      if (mounted) setState(() => _categories = cats);
    } catch (_) {}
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
    } catch (e) {
      if (mounted) {
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    } finally {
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
    if (_categoryFilter != null) {
      temp = temp.where((item) => item['category'] == _categoryFilter).toList();
    }
    if (_dateFrom != null) {
      temp = temp.where((item) => !(item['date'] as DateTime).isBefore(_dateFrom!)).toList();
    }
    if (_dateTo != null) {
      final end = DateTime(_dateTo!.year, _dateTo!.month, _dateTo!.day, 23, 59, 59);
      temp = temp.where((item) => !(item['date'] as DateTime).isAfter(end)).toList();
    }
    if (_minAmount != null) {
      temp = temp.where((item) => (item['montant'] as double) >= _minAmount!).toList();
    }
    if (_maxAmount != null) {
      temp = temp.where((item) => (item['montant'] as double) <= _maxAmount!).toList();
    }
    setState(() => _filteredTransactions = temp);
  }

  Future<void> _showAdvancedFilters() async {
    final minCtrl = TextEditingController(text: _minAmount?.toString() ?? '');
    final maxCtrl = TextEditingController(text: _maxAmount?.toString() ?? '');
    var from = _dateFrom;
    var to = _dateTo;
    String? cat = _categoryFilter;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filtres avancés', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                value: cat,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Toutes')),
                  ..._categories.map((c) => DropdownMenuItem(value: c.nom, child: Text(c.nom))),
                ],
                onChanged: (v) => setSheet(() => cat = v),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Montant min'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Montant max'))),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () async {
                    final p = await showDatePicker(context: ctx, initialDate: from ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                    if (p != null) setSheet(() => from = p);
                  },
                  child: Text(from == null ? 'Date début' : DateFormat('dd/MM/yy').format(from!)),
                )),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(
                  onPressed: () async {
                    final p = await showDatePicker(context: ctx, initialDate: to ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                    if (p != null) setSheet(() => to = p);
                  },
                  child: Text(to == null ? 'Date fin' : DateFormat('dd/MM/yy').format(to!)),
                )),
              ]),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _dateFrom = null; _dateTo = null; _minAmount = null; _maxAmount = null; _categoryFilter = null;
                    });
                    _applyFilters();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Réinitialiser'),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _dateFrom = from;
                      _dateTo = to;
                      _minAmount = double.tryParse(minCtrl.text.trim());
                      _maxAmount = double.tryParse(maxCtrl.text.trim());
                      _categoryFilter = cat;
                    });
                    _applyFilters();
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                  child: const Text('Appliquer', style: TextStyle(color: Colors.white)),
                )),
              ]),
            ],
          ),
        ),
      ),
    );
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
      try {
        if (type == 'income') {
          await _incomeService.delete(id);
        } else {
          await _expenseService.delete(id);
        }
        await _loadTransactions();
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          AppDialog.showSnack(context, e.toString(), type: DialogType.error);
        }
      }
    }
  }

  Future<void> _editTransaction(String id, String type) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          isIncome: type == 'income',
          transactionId: id,
        ),
      ),
    );
    if (result == true) {
      await _loadTransactions();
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Opérations", style: Theme.of(context).textTheme.headlineMedium),
                IconButton(
                  icon: const Icon(Icons.filter_list_rounded, color: AppColors.primary),
                  onPressed: _showAdvancedFilters,
                ),
              ],
            ),
            const SizedBox(height: 8),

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
                                child: InkWell(
                                  onTap: () => _editTransaction(op['id'], op['type']),
                                  borderRadius: BorderRadius.circular(16),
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
