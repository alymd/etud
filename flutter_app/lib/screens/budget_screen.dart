// lib/screens/budget_screen.dart
// Écran de gestion du budget mensuel avec alerte visuelle

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/finance_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  String _moisSelectionne = DateFormat('yyyy-MM').format(DateTime.now());

  @override
  void dispose() {
    _montantController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<FinanceProvider>();
    final budget = Budget(
      montant: double.parse(_montantController.text.replaceAll(',', '.')),
      mois: _moisSelectionne,
    );

    final success = await provider.saveBudget(budget);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Budget enregistré ✓' : provider.erreur ?? 'Erreur'),
          backgroundColor: success ? AppColors.success : AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final dashboard = provider.dashboard;
    final budget = provider.budget;

    // Pré-remplir si un budget existe
    if (budget != null && _montantController.text.isEmpty) {
      _montantController.text = budget.montant.toStringAsFixed(2);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Budget Mensuel'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Carte récapitulatif budget ────────────────────
            if (dashboard != null && dashboard.budgetMensuel > 0) ...[
              _BudgetSummaryCard(dashboard: dashboard),
              const SizedBox(height: 20),
            ],

            // ── Formulaire de définition du budget ────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Définir un budget',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Fixez votre limite de dépenses mensuelle',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Sélecteur de mois
                        _MoisSelector(
                          moisSelectionne: _moisSelectionne,
                          onChanged: (mois) =>
                              setState(() => _moisSelectionne = mois),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          controller: _montantController,
                          label: 'Montant du budget (MRU)',
                          hint: 'Ex: 1000.00',
                          icon: Icons.savings_rounded,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Montant obligatoire';
                            }
                            final cleaned = val.replaceAll(',', '.');
                            if (double.tryParse(cleaned) == null) {
                              return 'Montant invalide';
                            }
                            if (double.parse(cleaned) <= 0) {
                              return 'Le montant doit être positif';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: 'Enregistrer le budget',
                          onPressed: _saveBudget,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Conseils ──────────────────────────────────────
            const SizedBox(height: 20),
            _Conseils(),
          ],
        ),
      ),
    );
  }
}

// ── Widget résumé budget ─────────────────────────────────────
class _BudgetSummaryCard extends StatelessWidget {
  final dynamic dashboard;
  const _BudgetSummaryCard({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final isDepasse = dashboard.budgetDepasse as bool;
    final pourcentage = (dashboard.pourcentageBudget as double).clamp(0.0, 100.0);
    final color = isDepasse ? AppColors.danger : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDepasse
              ? [AppColors.danger, const Color(0xFFDC2626)]
              : AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDepasse ? AppColors.danger : AppColors.primary)
                .withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ce mois-ci',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isDepasse ? '🔴 Dépassé' : '✅ Dans le budget',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${NumberFormat('#,##0.00', 'fr_FR').format(dashboard.totalDepenses)} MRU',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'sur ${NumberFormat('#,##0.00', 'fr_FR').format(dashboard.budgetMensuel)} MRU',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pourcentage / 100,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isDepasse
                ? 'Dépassement : ${NumberFormat('#,##0.00', 'fr_FR').format((dashboard.totalDepenses - dashboard.budgetMensuel).abs())} MRU'
                : 'Reste : ${NumberFormat('#,##0.00', 'fr_FR').format(dashboard.budgetRestant)} MRU',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ── Sélecteur de mois ────────────────────────────────────────
class _MoisSelector extends StatelessWidget {
  final String moisSelectionne;
  final ValueChanged<String> onChanged;

  const _MoisSelector(
      {required this.moisSelectionne, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Générer les 12 prochains mois + les 6 mois passés
    final mois = <String>[];
    final now = DateTime.now();
    for (int i = -6; i <= 6; i++) {
      final date = DateTime(now.year, now.month + i);
      mois.add(DateFormat('yyyy-MM').format(date));
    }

    return DropdownButtonFormField<String>(
      value: moisSelectionne,
      decoration: InputDecoration(
        labelText: 'Mois',
        prefixIcon:
            const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      items: mois
          .map((m) => DropdownMenuItem(
                value: m,
                child: Text(
                  DateFormat('MMMM yyyy', 'fr_FR')
                      .format(DateFormat('yyyy-MM').parse(m)),
                  style: const TextStyle(fontSize: 15),
                ),
              ))
          .toList(),
      onChanged: (val) {
        if (val != null) onChanged(val);
      },
    );
  }
}

// ── Conseils financiers ──────────────────────────────────────
class _Conseils extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final conseils = [
      ('🎯', 'Règle 50/30/20', '50% besoins, 30% envies, 20% épargne'),
      ('📊', 'Suivez vos dépenses', 'Notez chaque dépense dès qu\'elle arrive'),
      ('🏦', 'Épargnez en premier',
          'Mettez de côté dès la réception de votre revenu'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Conseils financiers',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...conseils.map(
          (c) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Row(
              children: [
                Text(c.$1, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.$2,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(c.$3,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
