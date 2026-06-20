// lib/screens/depenses_screen.dart
// Écran de gestion des dépenses : liste, ajout, modification, suppression

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/finance_provider.dart';
import '../utils/constants.dart';
import '../widgets/transaction_form.dart';
import '../widgets/transaction_tile.dart';

class DepensesScreen extends StatelessWidget {
  const DepensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mes Dépenses'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          if (provider.depenses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _totalDepenses(provider.depenses),
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadDepenses(),
        color: AppColors.primary,
        child: provider.loadingDepenses
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : provider.depenses.isEmpty
                ? _EmptyDepenses()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.depenses.length,
                    itemBuilder: (context, index) {
                      final depense = provider.depenses[index];
                      return TransactionTile(
                        transaction: depense,
                        isRevenu: false,
                        onEdit: () => _showForm(context, depense),
                        onDelete: () => _confirmDelete(context, depense.id!),
                      );
                    },
                  ),
      ),
      // FIX: Explicit unique heroTag — see same fix in revenus_screen.dart
      // for why this is required.
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_depenses',
        onPressed: () => _showForm(context, null),
        backgroundColor: AppColors.danger,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  String _totalDepenses(List<Transaction> depenses) {
    final total = depenses.fold(0.0, (sum, d) => sum + d.montant);
    return '${NumberFormat('#,##0', 'fr_FR').format(total)} MRU';
  }

  void _showForm(BuildContext context, Transaction? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionForm(
        isRevenu: false,
        existing: existing,
        onSave: (transaction) async {
          final provider = context.read<FinanceProvider>();
          bool success;
          if (existing != null) {
            success = await provider.updateDepense(transaction);
          } else {
            success = await provider.addDepense(transaction);
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? existing != null
                        ? 'Dépense modifiée ✓'
                        : 'Dépense ajoutée ✓'
                    : provider.erreur ?? 'Erreur'),
                backgroundColor: success ? AppColors.success : AppColors.danger,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer la dépense'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette dépense ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(80, 40),
            ),
            onPressed: () async {
              Navigator.pop(context);
              final success =
                  await context.read<FinanceProvider>().deleteDepense(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Dépense supprimée ✓'
                        : 'Erreur de suppression'),
                    backgroundColor:
                        success ? AppColors.success : AppColors.danger,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _EmptyDepenses extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.dangerLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.trending_down_rounded,
                size: 40, color: AppColors.danger),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucune dépense enregistrée',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Appuyez sur + pour ajouter votre première dépense',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
