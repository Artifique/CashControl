import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/income_service.dart';
import '../../../core/services/expense_service.dart';
import '../../../core/services/category_service.dart';
import '../../../core/services/budget_alert_service.dart';
import '../../../core/models/category_model.dart';
import '../../../shared/widgets/success_dialog.dart';
import 'package:intl/intl.dart';

class AddTransactionScreen extends StatefulWidget {
  final bool isIncome;
  final String? transactionId;

  const AddTransactionScreen({
    super.key,
    required this.isIncome,
    this.transactionId,
  });

  bool get isEditMode => transactionId != null;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();
  final _categoryService = CategoryService();

  DateTime _selectedDate = DateTime.now();
  String? _selectedCategoryId;
  String _paymentMode = 'Carte';
  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  bool _isSaving = false;

  final List<String> _paymentModes = ['Carte', 'Espèces', 'Virement', 'Chèque', 'Autre'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final typeFilter = widget.isIncome ? 'income' : 'expense';
      final cats = await _categoryService.getByType(typeFilter);

      if (widget.isEditMode) {
        if (widget.isIncome) {
          final income = await _incomeService.getById(widget.transactionId!);
          if (income != null) {
            _amountController.text = income.montant.toString();
            _descController.text = income.description ?? '';
            _selectedDate = income.date;
            _selectedCategoryId = income.categoryId;
          }
        } else {
          final expense = await _expenseService.getById(widget.transactionId!);
          if (expense != null) {
            _amountController.text = expense.montant.toString();
            _descController.text = expense.description ?? '';
            _selectedDate = expense.date;
            _selectedCategoryId = expense.categoryId;
            _paymentMode = expense.modePaiement;
          }
        }
      }

      if (mounted) {
        setState(() {
          _categories = cats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      AppDialog.showSnack(context, 'Veuillez sélectionner une catégorie.',
          type: DialogType.warning);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final double amount = double.parse(_amountController.text.trim());
      final description = _descController.text.trim();

      if (widget.isIncome) {
        if (widget.isEditMode) {
          await _incomeService.update(
            id: widget.transactionId!,
            montant: amount,
            categoryId: _selectedCategoryId!,
            date: _selectedDate,
            description: description,
          );
        } else {
          await _incomeService.create(
            montant: amount,
            categoryId: _selectedCategoryId!,
            date: _selectedDate,
            description: description,
          );
        }

        if (mounted) {
          await AppDialog.show(
            context: context,
            type: DialogType.success,
            title: widget.isEditMode ? 'Revenu modifié !' : 'Revenu enregistré !',
            message:
                'Votre revenu de ${amount.toStringAsFixed(0)} FCFA a été ${widget.isEditMode ? 'mis à jour' : 'ajouté'} avec succès.',
            confirmText: 'Super !',
          );
          if (mounted) Navigator.pop(context, true);
        }
      } else {
        if (widget.isEditMode) {
          await _expenseService.update(
            id: widget.transactionId!,
            montant: amount,
            categoryId: _selectedCategoryId!,
            date: _selectedDate,
            description: description,
            modePaiement: _paymentMode,
          );
        } else {
          await _expenseService.create(
            montant: amount,
            categoryId: _selectedCategoryId!,
            date: _selectedDate,
            description: description,
            modePaiement: _paymentMode,
          );
        }

        final alerts = await BudgetAlertService().checkAndNotify();

        if (mounted) {
          if (alerts.any((a) => a.level == BudgetAlertLevel.exceeded)) {
            final exceeded = alerts.firstWhere((a) => a.level == BudgetAlertLevel.exceeded);
            await AppDialog.show(
              context: context,
              type: DialogType.error,
              title: '🚨 Budget dépassé !',
              message:
                  'Votre budget ${_periodLabel(exceeded.periode)} de ${exceeded.budget.toStringAsFixed(0)} FCFA est dépassé !\n\nDépensé : ${exceeded.spent.toStringAsFixed(0)} FCFA (${exceeded.percentage.toStringAsFixed(0)}%)',
              confirmText: 'J\'ai compris',
            );
          } else if (alerts.any((a) => a.level == BudgetAlertLevel.approaching)) {
            final approaching = alerts.firstWhere((a) => a.level == BudgetAlertLevel.approaching);
            await AppDialog.show(
              context: context,
              type: DialogType.warning,
              title: '⚠️ Budget bientôt atteint',
              message:
                  'Attention ! Votre budget ${_periodLabel(approaching.periode)} est utilisé à ${approaching.percentage.toStringAsFixed(0)}%.\n\nDépensé : ${approaching.spent.toStringAsFixed(0)} / ${approaching.budget.toStringAsFixed(0)} FCFA',
              confirmText: 'OK',
            );
          } else {
            await AppDialog.show(
              context: context,
              type: DialogType.success,
              title: widget.isEditMode ? 'Dépense modifiée !' : 'Dépense enregistrée !',
              message:
                  'Votre dépense de ${amount.toStringAsFixed(0)} FCFA a été ${widget.isEditMode ? 'mise à jour' : 'ajoutée'} avec succès.',
              confirmText: 'Parfait !',
            );
          }
          if (mounted) Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        await AppDialog.show(
          context: context,
          type: DialogType.error,
          title: 'Erreur',
          message: e.toString(),
          confirmText: 'Réessayer',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _periodLabel(String periode) {
    const labels = {
      'daily': 'quotidien',
      'weekly': 'hebdomadaire',
      'monthly': 'mensuel',
      'yearly': 'annuel',
    };
    return labels[periode] ?? periode;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = widget.isEditMode
        ? (widget.isIncome ? "Modifier le revenu" : "Modifier la dépense")
        : (widget.isIncome ? "Nouveau Revenu" : "Nouvelle Dépense");
    final themeColor = widget.isIncome ? AppColors.income : AppColors.expense;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: themeColor),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: "0.00 FCFA",
                        hintStyle: TextStyle(color: themeColor.withOpacity(0.5)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 24),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: themeColor, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Montant obligatoire";
                        final val = double.tryParse(value);
                        if (val == null || val <= 0) return "Montant supérieur à 0 requis";
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    const Text("Catégorie", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      hint: const Text("Sélectionner une catégorie"),
                      items: _categories.map((cat) => DropdownMenuItem(
                        value: cat.id,
                        child: Row(children: [
                          Container(width: 12, height: 12, decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle)),
                          const SizedBox(width: 12),
                          Text(cat.nom),
                        ]),
                      )).toList(),
                      onChanged: (val) => setState(() => _selectedCategoryId = val),
                    ),
                    const SizedBox(height: 24),
                    const Text("Date de l'opération", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(DateFormat('dd MMMM yyyy', 'fr_FR').format(_selectedDate), style: const TextStyle(fontSize: 16)),
                            const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (!widget.isIncome) ...[
                      const Text("Mode de paiement", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _paymentMode,
                        items: _paymentModes.map((mode) => DropdownMenuItem(value: mode, child: Text(mode))).toList(),
                        onChanged: (val) { if (val != null) setState(() => _paymentMode = val); },
                      ),
                      const SizedBox(height: 24),
                    ],
                    const Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: "Description facultative..."),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: widget.isIncome ? [AppColors.income, const Color(0xff059669)] : [AppColors.expense, const Color(0xffDC2626)]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          onPressed: _isSaving ? null : _saveTransaction,
                          child: _isSaving
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  widget.isEditMode ? "Mettre à jour" : "Enregistrer",
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
