// lib/widgets/transaction_form.dart
// Formulaire modal (BottomSheet) pour ajouter ou modifier une transaction

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import 'custom_button.dart';
import 'custom_text_field.dart';

class TransactionForm extends StatefulWidget {
  final bool isRevenu;
  final Transaction? existing;
  final Function(Transaction) onSave;

  const TransactionForm({
    super.key,
    required this.isRevenu,
    this.existing,
    required this.onSave,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _categorieSelectionnee;
  late DateTime _dateSelectionnee;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final categories = widget.isRevenu
        ? AppCategories.revenus
        : AppCategories.depenses;

    // Pré-remplir si modification
    if (widget.existing != null) {
      _montantController.text = widget.existing!.montant.toStringAsFixed(2);
      _descriptionController.text = widget.existing!.description ?? '';
      _categorieSelectionnee = widget.existing!.categorie;
      _dateSelectionnee = DateTime.parse(widget.existing!.date);
    } else {
      _categorieSelectionnee = categories.first;
      _dateSelectionnee = DateTime.now();
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final transaction = Transaction(
      id: widget.existing?.id,
      montant: double.parse(
          _montantController.text.replaceAll(',', '.')),
      categorie: _categorieSelectionnee,
      description: _descriptionController.text.trim(),
      date: DateFormat('yyyy-MM-dd').format(_dateSelectionnee),
    );

    Navigator.pop(context);
    widget.onSave(transaction);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('fr'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _dateSelectionnee = picked);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isRevenu ? AppColors.success : AppColors.danger;
    final categories = widget.isRevenu
        ? AppCategories.revenus
        : AppCategories.depenses;
    final isEditing = widget.existing != null;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barre de poignée
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Titre du formulaire
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  widget.isRevenu
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isEditing
                    ? 'Modifier ${widget.isRevenu ? 'le revenu' : 'la dépense'}'
                    : 'Ajouter ${widget.isRevenu ? 'un revenu' : 'une dépense'}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Form(
            key: _formKey,
            child: Column(
              children: [
                // Montant
                CustomTextField(
                  controller: _montantController,
                  label: 'Montant (MRU) *',
                  hint: 'Ex: 500.00',
                  icon: Icons.attach_money_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Montant obligatoire';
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
                const SizedBox(height: 14),

                // Catégorie
                DropdownButtonFormField<String>(
                  value: _categorieSelectionnee,
                  decoration: InputDecoration(
                    labelText: 'Catégorie *',
                    prefixIcon: Icon(
                      AppCategories.getCategoryIcon(_categorieSelectionnee),
                      color: AppColors.primary,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  items: categories
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Row(
                              children: [
                                Icon(
                                    AppCategories.getCategoryIcon(cat),
                                    size: 18,
                                    color: AppColors.textSecondary),
                                const SizedBox(width: 8),
                                Text(cat),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _categorieSelectionnee = val);
                    }
                  },
                ),
                const SizedBox(height: 14),

                // Description
                CustomTextField(
                  controller: _descriptionController,
                  label: 'Description (optionnel)',
                  hint: 'Ajoutez une note...',
                  icon: Icons.notes_rounded,
                  maxLines: 2,
                ),
                const SizedBox(height: 14),

                // Sélecteur de date
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Date *',
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12),
                            ),
                            Text(
                              DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                                  .format(_dateSelectionnee),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textHint),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Bouton sauvegarder
                CustomButton(
                  text: isEditing ? 'Modifier' : 'Enregistrer',
                  color: color,
                  isLoading: _isSaving,
                  onPressed: _submit,
                  icon: isEditing
                      ? Icons.check_rounded
                      : Icons.add_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
