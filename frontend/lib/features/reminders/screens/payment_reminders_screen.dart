import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/colors.dart';
import '../../../core/models/payment_reminder_model.dart';
import '../../../core/services/payment_reminder_service.dart';
import '../../../shared/widgets/success_dialog.dart';

class PaymentRemindersScreen extends StatefulWidget {
  const PaymentRemindersScreen({super.key});

  @override
  State<PaymentRemindersScreen> createState() => _PaymentRemindersScreenState();
}

class _PaymentRemindersScreenState extends State<PaymentRemindersScreen> {
  final _service = PaymentReminderService();
  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');
  List<PaymentReminderModel> _reminders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final list = await _service.getAll();
      if (mounted) setState(() { _reminders = list; _isLoading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    }
  }

  Future<void> _showForm([PaymentReminderModel? reminder]) async {
    final libelleCtrl = TextEditingController(text: reminder?.libelle ?? '');
    final montantCtrl = TextEditingController(text: reminder != null ? reminder.montant.toString() : '');
    var date = reminder?.dateEcheance ?? DateTime.now().add(const Duration(days: 7));

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(reminder == null ? 'Nouveau rappel' : 'Modifier le rappel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: libelleCtrl, decoration: const InputDecoration(labelText: 'Libellé (ex: Loyer)')),
            TextField(controller: montantCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Montant FCFA')),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                final picked = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                if (picked != null) date = picked;
              },
              child: Text('Échéance : ${DateFormat('dd/MM/yyyy').format(date)}'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final montant = double.tryParse(montantCtrl.text.trim());
              if (libelleCtrl.text.trim().isEmpty || montant == null || montant <= 0) return;
              try {
                if (reminder == null) {
                  await _service.create(libelle: libelleCtrl.text.trim(), montant: montant, dateEcheance: date);
                } else {
                  await _service.update(id: reminder.id, libelle: libelleCtrl.text.trim(), montant: montant, dateEcheance: date);
                }
                if (ctx.mounted) Navigator.pop(ctx, true);
              } catch (e) {
                if (ctx.mounted) AppDialog.showSnack(ctx, e.toString(), type: DialogType.error);
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Rappels de paiement', style: TextStyle(fontWeight: FontWeight.bold))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _reminders.isEmpty
              ? const Center(child: Text('Aucun rappel configuré'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reminders.length,
                  itemBuilder: (_, i) {
                    final r = _reminders[i];
                    final color = r.isOverdue ? AppColors.expense : r.isDueSoon ? AppColors.warning : AppColors.income;
                    return Card(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      child: ListTile(
                        leading: Icon(Icons.payment_rounded, color: color),
                        title: Text(r.libelle, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Échéance : ${DateFormat('dd MMM yyyy', 'fr_FR').format(r.dateEcheance)}'),
                        trailing: Text(_currency.format(r.montant), style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                        onTap: () => _showForm(r),
                        onLongPress: () async {
                          await _service.delete(r.id);
                          await _load();
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
