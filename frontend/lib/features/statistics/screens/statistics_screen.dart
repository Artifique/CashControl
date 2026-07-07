import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/colors.dart';
import '../../../core/services/stats_service.dart';
import '../../../core/services/export_service.dart';
import '../../../shared/widgets/success_dialog.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final _statsService = StatsService();
  final _exportService = ExportService();
  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');

  bool _isLoading = true;
  List<Map<String, dynamic>> _monthly = [];
  List<Map<String, dynamic>> _balanceEvolution = [];
  Map<String, double> _categories = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final monthly = await _statsService.getMonthlyComparison(6);
      final evolution = await _statsService.getBalanceEvolution(6);
      final cats = await _statsService.getCategoryBreakdown(now.year, now.month);
      if (mounted) {
        setState(() {
          _monthly = monthly;
          _balanceEvolution = evolution;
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

  Future<void> _export(String type) async {
    try {
      if (type == 'csv') {
        await _exportService.exportCsv();
      } else {
        await _exportService.exportPdf();
      }
    } catch (e) {
      if (mounted) AppDialog.showSnack(context, e.toString(), type: DialogType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download_rounded),
            onSelected: _export,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'csv', child: Text('Exporter CSV')),
              PopupMenuItem(value: 'pdf', child: Text('Exporter PDF')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primary,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('Comparaison Revenus / Dépenses', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _barChart(isDark),
                  const SizedBox(height: 32),
                  Text('Évolution du solde', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _lineChart(isDark),
                  const SizedBox(height: 32),
                  Text('Dépenses par catégorie (mois)', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _categoryList(isDark),
                ],
              ),
            ),
    );
  }

  Widget _barChart(bool isDark) {
    if (_monthly.isEmpty) return const Text('Aucune donnée');
    final maxY = _monthly.fold<double>(0, (m, e) {
      final hi = (e['incomes'] as double) > (e['expenses'] as double) ? e['incomes'] as double : e['expenses'] as double;
      return hi > m ? hi : m;
    });

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY * 1.2 + 1,
          barGroups: List.generate(_monthly.length, (i) {
            final m = _monthly[i];
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(toY: m['incomes'] as double, color: AppColors.income, width: 10, borderRadius: BorderRadius.circular(4)),
                BarChartRodData(toY: m['expenses'] as double, color: AppColors.expense, width: 10, borderRadius: BorderRadius.circular(4)),
              ],
            );
          }),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) => Text(_monthly[v.toInt()]['label'].toString().split(' ').first, style: const TextStyle(fontSize: 10)),
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _lineChart(bool isDark) {
    if (_balanceEvolution.isEmpty) return const Text('Aucune donnée');
    final spots = List.generate(_balanceEvolution.length, (i) {
      return FlSpot(i.toDouble(), _balanceEvolution[i]['balance'] as double);
    });
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5)),
      ),
      child: LineChart(
        LineChartData(
          minY: minY - 1000,
          maxY: maxY + 1000,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: AppColors.primary.withOpacity(0.1)),
            ),
          ],
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _categoryList(bool isDark) {
    if (_categories.isEmpty) return const Text('Aucune dépense ce mois');
    return Column(
      children: _categories.entries.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(e.key)),
              Text(_currency.format(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
