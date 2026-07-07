import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/income_service.dart';
import '../../../core/services/expense_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/budget_service.dart';
import '../../statistics/screens/statistics_screen.dart';
import '../../../core/models/income_model.dart';
import '../../../core/models/expense_model.dart';
import 'package:intl/intl.dart';
import '../../profile/screens/notifications_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/models/user_model.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onSeeAll;

  const DashboardScreen({super.key, this.onSeeAll});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _incomeService = IncomeService();
  final _expenseService = ExpenseService();
  final _notificationService = NotificationService();
  final _budgetService = BudgetService();
  final _authService = AuthService();

  String _userName = 'Utilisateur';

  bool _isLoading = true;
  double _totalIncomes = 0.0;
  double _totalExpenses = 0.0;
  double _balance = 0.0;
  double _budgetRemaining = 0.0;
  double _monthlyBudget = 0.0;
  int _unreadNotifications = 0;
  List<Map<String, dynamic>> _recentTransactions = [];
  Map<String, double> _categoryExpenses = {};

  final _currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');
  final _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initializeUsername();
    _loadDashboardData();
  }

  void _initializeUsername() {
    final user = _authService.currentUser;
    if (user != null && user.email != null) {
      if (user.email == 'fombadaouda72@gmail.com') {
        _userName = 'Daouda Fomba';
      } else {
        final parts = user.email!.split('@').first.split(RegExp(r'[._-]'));
        _userName = parts.map((p) {
          if (p.isEmpty) return '';
          return p[0].toUpperCase() + p.substring(1);
        }).join(' ');
      }
    }
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final List<IncomeModel> incomes = await _incomeService.getByMonth(_now.year, _now.month);
      final List<ExpenseModel> expenses = await _expenseService.getByMonth(_now.year, _now.month);
      final int unread = await _notificationService.getUnreadCount();
      final profile = await _authService.getCurrentUserProfile();

      _totalIncomes = incomes.fold(0.0, (sum, i) => sum + i.montant);
      _totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.montant);
      _balance = _totalIncomes - _totalExpenses;
      _unreadNotifications = unread;
      if (profile != null) {
        _userName = "${profile.prenom} ${profile.nom}";
      }

      final budgetMap = await _budgetService.getAllAsMap();
      _monthlyBudget = budgetMap['monthly'] ?? 0.0;
      _budgetRemaining = _monthlyBudget > 0 ? _monthlyBudget - _totalExpenses : 0.0;

      _categoryExpenses = await _expenseService.getGroupedByCategory(_now.year, _now.month);

      // Transactions récentes mélangées
      final List<Map<String, dynamic>> allOps = [
        ...incomes.map((inc) => {
          'type': 'income',
          'montant': inc.montant,
          'date': inc.date,
          'description': inc.description ?? 'Revenu',
          'category': inc.category?.nom ?? 'Salaire',
          'color': inc.category?.couleur ?? '#10B981',
        }),
        ...expenses.map((exp) => {
          'type': 'expense',
          'montant': exp.montant,
          'date': exp.date,
          'description': exp.description ?? 'Dépense',
          'category': exp.category?.nom ?? 'Autre',
          'color': exp.category?.couleur ?? '#EF4444',
        }),
      ];
      allOps.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
      _recentTransactions = allOps.take(4).toList();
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final monthLabel = DateFormat('MMMM yyyy', 'fr_FR').format(_now);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Fixe
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? AppColors.darkCard : AppColors.lightBorder.withOpacity(0.5),
                          border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5),
                        ),
                        child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Bonjour,",
                            style: TextStyle(
                              color: isDark ? Colors.white60 : AppColors.textSecondaryLight,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _userName,
                            style: TextStyle(
                              color: isDark ? Colors.white : AppColors.textPrimaryLight,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.bar_chart_rounded, size: 26),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen())),
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_none_rounded, size: 28),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                            ).then((_) => _loadDashboardData()),
                          ),
                          if (_unreadNotifications > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(color: AppColors.expense, shape: BoxShape.circle),
                                child: Center(
                                  child: Text('$_unreadNotifications', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Corps Défilant
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Solde
                      _isLoading ? _shimmer(size.width, 160) : _buildBalanceCard(monthLabel),
                      const SizedBox(height: 24),

                      // Stats rapides
                      _isLoading ? _shimmer(size.width, 80) : _buildQuickStatsRow(),
                      if (!_isLoading && _monthlyBudget > 0) ...[
                        const SizedBox(height: 16),
                        _buildBudgetRemainingCard(isDark),
                      ],
                      const SizedBox(height: 32),

                      // Graphique
                      Text("Dépenses par catégorie", style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      _isLoading ? _shimmer(size.width, 220) : _buildChartCard(isDark),
                      const SizedBox(height: 32),

                      // Transactions récentes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Transactions récentes", style: Theme.of(context).textTheme.titleLarge),
                          if (_recentTransactions.isNotEmpty)
                            TextButton(
                              onPressed: widget.onSeeAll,
                              child: const Text("Voir tout", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _isLoading
                          ? Column(children: List.generate(3, (i) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _shimmer(size.width, 70))))
                          : _buildRecentList(isDark),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(String monthLabel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Solde du mois ($monthLabel)", style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 8),
          Text(_currencyFormat.format(_balance), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _summaryItem("Revenus", _totalIncomes, Icons.arrow_downward_rounded)),
              const SizedBox(width: 8),
              Container(width: 1, height: 40, color: Colors.white24),
              const SizedBox(width: 8),
              Expanded(child: _summaryItem("Dépenses", _totalExpenses, Icons.arrow_upward_rounded)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, double amount, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _currencyFormat.format(amount),
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetRemainingCard(bool isDark) {
    final isLow = _budgetRemaining < _monthlyBudget * 0.2;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isLow ? AppColors.warning : AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.account_balance_wallet_rounded, color: isLow ? AppColors.warning : AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Budget mensuel restant', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryDark)),
            Text(_currencyFormat.format(_budgetRemaining > 0 ? _budgetRemaining : 0),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isLow ? AppColors.warning : null)),
          ])),
          Text('sur ${_currencyFormat.format(_monthlyBudget)}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryDark)),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    final savings = _balance > 0 ? _balance : 0.0;
    final rate = _totalIncomes > 0 ? (savings / _totalIncomes) * 100 : 0.0;
    return Row(
      children: [
        Expanded(child: _statCard("Économies", _currencyFormat.format(savings), "${rate.toStringAsFixed(1)}% des revenus", Icons.savings_rounded, AppColors.income)),
        const SizedBox(width: 16),
        Expanded(child: _statCard("Taux consommation", _totalIncomes > 0 ? "${((_totalExpenses / _totalIncomes) * 100).toStringAsFixed(0)}%" : "0%", "Dépenses/Revenus", Icons.pie_chart_rounded, AppColors.warning)),
      ],
    );
  }

  Widget _statCard(String title, String value, String subtitle, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondaryDark)),
          ])),
        ],
      ),
    );
  }

  Widget _buildChartCard(bool isDark) {
    if (_categoryExpenses.isEmpty) {
      return Container(
        height: 180, alignment: Alignment.center,
        decoration: BoxDecoration(color: isDark ? AppColors.darkCard : Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5))),
        child: const Text("Aucune dépense ce mois-ci."),
      );
    }

    final palette = [AppColors.primary, AppColors.accent, AppColors.warning, Colors.cyan, Colors.pinkAccent, Colors.orange];
    int i = 0;
    final sections = _categoryExpenses.entries.map((e) {
      final color = palette[i++ % palette.length];
      return PieChartSectionData(color: color, value: e.value, title: '${((e.value / _totalExpenses) * 100).toStringAsFixed(0)}%', radius: 40, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white));
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: isDark ? AppColors.darkCard : Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5))),
      child: Row(
        children: [
          Expanded(flex: 4, child: SizedBox(height: 160, child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 40, sectionsSpace: 2)))),
          const SizedBox(width: 16),
          Expanded(flex: 5, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_categoryExpenses.length, (idx) {
              final key = _categoryExpenses.keys.elementAt(idx);
              final val = _categoryExpenses[key]!;
              final color = palette[idx % palette.length];
              return Padding(padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(key, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight))),
                  Text(_currencyFormat.format(val), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ]),
              );
            }),
          )),
        ],
      ),
    );
  }

  Widget _buildRecentList(bool isDark) {
    if (_recentTransactions.isEmpty) {
      return const Center(child: Text("Aucune transaction ce mois-ci."));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recentTransactions.length,
      itemBuilder: (context, index) {
        final op = _recentTransactions[index];
        final isIncome = op['type'] == 'income';
        final color = Color(int.parse(op['color'].replaceFirst('#', '0xff')));

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(isIncome ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: color, size: 20)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(op['description'], style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
                const SizedBox(height: 4),
                Text(op['category'], style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryDark)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text("${isIncome ? '+' : '-'} ${_currencyFormat.format(op['montant'])}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isIncome ? AppColors.income : AppColors.expense)),
                const SizedBox(height: 4),
                Text(DateFormat('dd MMM', 'fr_FR').format(op['date']), style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryDark)),
              ]),
            ],
          ),
        );
      },
    );
  }

  Widget _shimmer(double width, double height) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[900]!,
      highlightColor: Colors.grey[850]!,
      child: Container(width: width, height: height, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(24))),
    );
  }
}
