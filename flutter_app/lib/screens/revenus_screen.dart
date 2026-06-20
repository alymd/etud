// lib/screens/revenus_screen.dart
// Écran de gestion des revenus : liste, ajout, modification, suppression

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/finance_provider.dart';
import '../utils/constants.dart';
import '../widgets/transaction_form.dart';
import '../widgets/transaction_tile.dart';

class RevenusScreen extends StatelessWidget {
  const RevenusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mes Revenus'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          if (provider.revenus.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _totalRevenus(provider.revenus),
                    style: const TextStyle(
                      color: AppColors.success,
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
        onRefresh: () => provider.loadRevenus(),
        color: AppColors.primary,
        child: provider.loadingRevenus
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : provider.revenus.isEmpty
                ? _EmptyRevenus()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.revenus.length,
                    itemBuilder: (context, index) {
                      final revenu = provider.revenus[index];
                      return TransactionTile(
                        transaction: revenu,
                        isRevenu: true,
                        onEdit: () => _showForm(context, revenu),
                        onDelete: () => _confirmDelete(context, revenu.id!),
                      );
                    },
                  ),
      ),
      // FIX: Explicit unique heroTag. HomeScreen keeps every tab mounted at
      // once inside an IndexedStack, so this FAB and the one in
      // DepensesScreen exist in the tree simultaneously. Without a unique
      // tag they both use the default FAB hero tag, which throws
      // "multiple heroes share the same tag" during navigation transitions
      // and breaks rendering (blank screen, no visible error to the user).
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_revenus',
        onPressed: () => _showForm(context, null),
        backgroundColor: AppColors.success,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  String _totalRevenus(List<Transaction> revenus) {
    final total = revenus.fold(0.0, (sum, r) => sum + r.montant);
    return '${NumberFormat('#,##0', 'fr_FR').format(total)} MRU';
  }

  void _showForm(BuildContext context, Transaction? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionForm(
        isRevenu: true,
        existing: existing,
        onSave: (transaction) async {
          final provider = context.read<FinanceProvider>();
          bool success;
          if (existing != null) {
            success = await provider.updateRevenu(transaction);
          } else {
            success = await provider.addRevenu(transaction);
          }
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? existing != null
                        ? 'Revenu modifié ✓'
                        : 'Revenu ajouté ✓'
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
        title: const Text('Supprimer le revenu'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce revenu ?'),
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
                  await context.read<FinanceProvider>().deleteRevenu(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        success ? 'Revenu supprimé ✓' : 'Erreur de suppression'),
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

class _EmptyRevenus extends StatelessWidget {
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
              color: AppColors.successLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.trending_up_rounded,
                size: 40, color: AppColors.success),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun revenu enregistré',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Appuyez sur + pour ajouter votre premier revenu',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
