import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/admin_service.dart';
import '../../../shared/widgets/success_dialog.dart';

class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  final _service = AdminService();
  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _service.getGlobalStats();
      if (mounted) setState(() { _stats = stats; _isLoading = false; });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppDialog.showSnack(context, e.toString(), type: DialogType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques globales', style: TextStyle(fontWeight: FontWeight.bold))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _card('Utilisateurs', '${_stats!['userCount']}', Icons.people_rounded, isDark),
                  _card('Opérations revenus', '${_stats!['incomeCount']}', Icons.trending_up_rounded, isDark),
                  _card('Opérations dépenses', '${_stats!['expenseCount']}', Icons.trending_down_rounded, isDark),
                  _card('Total revenus', _currency.format(_stats!['totalIncomes']), Icons.savings_rounded, isDark),
                  _card('Total dépenses', _currency.format(_stats!['totalExpenses']), Icons.shopping_cart_rounded, isDark),
                  _card('Solde global', _currency.format(_stats!['balance']), Icons.account_balance_wallet_rounded, isDark),
                ],
              ),
            ),
    );
  }

  Widget _card(String title, String value, IconData icon, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: AppColors.textSecondaryDark)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ])),
        ],
      ),
    );
  }
}
