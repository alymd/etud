// lib/screens/stats_screen.dart
// Écran de statistiques avec graphiques fl_chart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/finance_provider.dart';
import '../utils/constants.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final dashboard = provider.dashboard;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Dépenses'),
            Tab(text: 'Revenus vs Dépenses'),
          ],
        ),
      ),
      body: dashboard == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                // ── Onglet 1: Répartition des dépenses ────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (dashboard.depensesParCategorie.isEmpty)
                        _EmptyStats(message: 'Aucune dépense à afficher')
                      else ...[
                        _SectionTitle('Répartition par catégorie'),
                        const SizedBox(height: 16),
                        _PieChartCard(
                          data: dashboard.depensesParCategorie,
                          touchedIndex: _touchedIndex,
                          onTouch: (i) =>
                              setState(() => _touchedIndex = i),
                        ),
                        const SizedBox(height: 16),
                        _CategoryLegend(
                            data: dashboard.depensesParCategorie),
                      ],
                    ],
                  ),
                ),

                // ── Onglet 2: Comparaison revenus/dépenses ────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _SectionTitle('Revenus vs Dépenses'),
                      const SizedBox(height: 16),
                      _BarChartCard(
                        totalRevenus: dashboard.totalRevenus,
                        totalDepenses: dashboard.totalDepenses,
                      ),
                      const SizedBox(height: 16),
                      _SoldeCard(
                        solde: dashboard.solde,
                        totalRevenus: dashboard.totalRevenus,
                        totalDepenses: dashboard.totalDepenses,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ── Graphique camembert dépenses par catégorie ─────────────
class _PieChartCard extends StatelessWidget {
  final Map<String, double> data;
  final int touchedIndex;
  final ValueChanged<int> onTouch;

  const _PieChartCard({
    required this.data,
    required this.touchedIndex,
    required this.onTouch,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final total = data.values.fold(0.0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (response?.touchedSection != null) {
                      onTouch(
                          response!.touchedSection!.touchedSectionIndex);
                    } else {
                      onTouch(-1);
                    }
                  },
                ),
                sections: entries.asMap().entries.map((e) {
                  final i = e.key;
                  final entry = e.value;
                  final isTouched = i == touchedIndex;
                  final pct = (entry.value / total * 100);

                  return PieChartSectionData(
                    color: AppColors.categoryColors[
                        i % AppColors.categoryColors.length],
                    value: entry.value,
                    title: isTouched
                        ? '${pct.toStringAsFixed(1)}%'
                        : '',
                    radius: isTouched ? 80 : 65,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 50,
              ),
            ),
          ),
          // Centre du camembert
          if (touchedIndex >= 0 && touchedIndex < entries.length) ...[
            const SizedBox(height: 12),
            Text(
              entries[touchedIndex].key,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 15,
              ),
            ),
            Text(
              '${NumberFormat('#,##0.00', 'fr_FR').format(entries[touchedIndex].value)} MRU',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Légende catégories ───────────────────────────────────────
class _CategoryLegend extends StatelessWidget {
  final Map<String, double> data;
  const _CategoryLegend({required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final total = data.values.fold(0.0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: entries.asMap().entries.map((e) {
          final i = e.key;
          final entry = e.value;
          final pct = (entry.value / total * 100);
          final color =
              AppColors.categoryColors[i % AppColors.categoryColors.length];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '${pct.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${NumberFormat('#,##0', 'fr_FR').format(entry.value)} MRU',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Graphique barres revenus vs dépenses ────────────────────
class _BarChartCard extends StatelessWidget {
  final double totalRevenus;
  final double totalDepenses;

  const _BarChartCard(
      {required this.totalRevenus, required this.totalDepenses});

  @override
  Widget build(BuildContext context) {
    final maxY = [totalRevenus, totalDepenses]
            .reduce((a, b) => a > b ? a : b) *
        1.2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: maxY > 0 ? maxY : 1000,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: Colors.grey.shade100,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, _) {
                        switch (val.toInt()) {
                          case 0:
                            return const Text('Revenus',
                                style: TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12));
                          case 1:
                            return const Text('Dépenses',
                                style: TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12));
                          default:
                            return const SizedBox();
                        }
                      },
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: totalRevenus,
                        color: AppColors.success,
                        width: 50,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY > 0 ? maxY : 1000,
                          color: AppColors.successLight,
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: totalDepenses,
                        color: AppColors.danger,
                        width: 50,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY > 0 ? maxY : 1000,
                          color: AppColors.dangerLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Carte solde ──────────────────────────────────────────────
class _SoldeCard extends StatelessWidget {
  final double solde;
  final double totalRevenus;
  final double totalDepenses;

  const _SoldeCard(
      {required this.solde,
      required this.totalRevenus,
      required this.totalDepenses});

  @override
  Widget build(BuildContext context) {
    final isPositif = solde >= 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isPositif ? AppColors.successLight : AppColors.dangerLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isPositif ? '📈 Bilan positif' : '📉 Bilan négatif',
                style: TextStyle(
                  color: isPositif ? AppColors.success : AppColors.danger,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${NumberFormat('#,##0.00', 'fr_FR').format(solde)} MRU',
                style: TextStyle(
                  color: isPositif ? AppColors.success : AppColors.danger,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(
            isPositif
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: isPositif ? AppColors.success : AppColors.danger,
            size: 40,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _EmptyStats extends StatelessWidget {
  final String message;
  const _EmptyStats({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 60, color: AppColors.textHint.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(message,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 15),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
