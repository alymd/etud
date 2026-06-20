// lib/screens/dashboard_screen.dart
// Tableau de bord principal avec solde, totaux, budget et dernières transactions

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_provider.dart';
import '../services/finance_provider.dart';
import '../utils/constants.dart';
import '../widgets/stat_card.dart';
import '../widgets/transaction_tile.dart';
import 'auth/login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final financeProvider = context.watch<FinanceProvider>();
    final dashboard = financeProvider.dashboard;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => context.read<FinanceProvider>().loadDashboard(),
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // ── AppBar avec gradient ──────────────────────────
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.primary,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () async {
                    await context.read<AuthProvider>().logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.primaryGradient,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Bonjour, ${authProvider.utilisateur?.nom ?? ''} 👋',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Solde principal
                          financeProvider.loadingDashboard
                              ? const CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2)
                              : Text(
                                  _formatMontant(dashboard?.solde ?? 0),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                          const SizedBox(height: 4),
                          const Text(
                            'Solde actuel',
                            style: TextStyle(color: Colors.white60, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Alerte budget dépassé ─────────────────
                    if (dashboard?.budgetDepasse == true) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: AppColors.danger, size: 22),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '⚠️ Budget mensuel dépassé ! Vous avez dépensé ${_formatMontant((dashboard?.totalDepenses ?? 0) - (dashboard?.budgetMensuel ?? 0))} de plus que prévu.',
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── 4 cartes statistiques ─────────────────
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Revenus',
                            amount: dashboard?.totalRevenus ?? 0,
                            icon: Icons.trending_up_rounded,
                            color: AppColors.success,
                            bgColor: AppColors.successLight,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Dépenses',
                            amount: dashboard?.totalDepenses ?? 0,
                            icon: Icons.trending_down_rounded,
                            color: AppColors.danger,
                            bgColor: AppColors.dangerLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Budget',
                            amount: dashboard?.budgetMensuel ?? 0,
                            icon: Icons.savings_rounded,
                            color: AppColors.primary,
                            bgColor: AppColors.primary.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'Restant',
                            amount: dashboard?.budgetRestant ?? 0,
                            icon: Icons.account_balance_wallet_rounded,
                            color: (dashboard?.budgetRestant ?? 0) >= 0
                                ? AppColors.warning
                                : AppColors.danger,
                            bgColor: (dashboard?.budgetRestant ?? 0) >= 0
                                ? AppColors.warningLight
                                : AppColors.dangerLight,
                          ),
                        ),
                      ],
                    ),

                    // ── Barre de progression budget ────────────
                    if ((dashboard?.budgetMensuel ?? 0) > 0) ...[
                      const SizedBox(height: 20),
                      _BudgetProgressBar(
                        depenses: dashboard?.totalDepenses ?? 0,
                        budget: dashboard?.budgetMensuel ?? 0,
                        pourcentage: dashboard?.pourcentageBudget ?? 0,
                      ),
                    ],

                    // ── Dernières transactions ─────────────────
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Dernières transactions',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (financeProvider.loadingDashboard)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColors.primary),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (dashboard == null || dashboard.derniereTransactions.isEmpty)
                      _EmptyState()
                    else
                      ...dashboard.derniereTransactions.map(
                        (t) => TransactionTile(transaction: t),
                      ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMontant(double montant) {
    final formatter = NumberFormat('#,##0.00', 'fr_FR');
    return '${formatter.format(montant)} MRU';
  }
}

// ── Widget : Barre de progression budget ──────────────────────
class _BudgetProgressBar extends StatelessWidget {
  final double depenses;
  final double budget;
  final double pourcentage;

  const _BudgetProgressBar({
    required this.depenses,
    required this.budget,
    required this.pourcentage,
  });

  @override
  Widget build(BuildContext context) {
    final isDepasse = depenses > budget;
    final color = isDepasse ? AppColors.danger : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Budget mensuel',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
              Text(
                '${pourcentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (pourcentage / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dépensé: ${NumberFormat('#,##0.00', 'fr_FR').format(depenses)} MRU',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              Text(
                'Budget: ${NumberFormat('#,##0.00', 'fr_FR').format(budget)} MRU',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded,
              size: 48, color: AppColors.textHint.withOpacity(0.5)),
          const SizedBox(height: 12),
          const Text(
            'Aucune transaction',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: 15),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ajoutez vos premiers revenus ou dépenses',
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
