import 'dart:convert';

// ════════════════════════════════════════════════════════════
// MODÈLE UTILISATEUR
// ════════════════════════════════════════════════════════════
class Utilisateur {
  final int id;
  final String nom;
  final String email;
  final String role;
  final String token;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.token,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'],
      nom: json['nom'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'USER',
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'role': role,
      'token': token,
    };
  }
}

// ════════════════════════════════════════════════════════════
// MODÈLE TRANSACTION (REVENU / DEPENSE)
// ════════════════════════════════════════════════════════════
class Transaction {
  final int? id;
  final double montant;
  final String categorie;
  final String? description;
  final String date;
  final String? type; // "REVENU" ou "DEPENSE"

  Transaction({
    this.id,
    required this.montant,
    required this.categorie,
    this.description,
    required this.date,
    this.type,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      montant: (json['montant'] as num).toDouble(),
      categorie: json['categorie'] ?? '',
      description: json['description'],
      date: json['date'] ?? '',
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'montant': montant,
      'categorie': categorie,
      'description': description ?? '',
      'date': date,
    };
  }
}

// ════════════════════════════════════════════════════════════
// MODÈLE BUDGET
// ════════════════════════════════════════════════════════════
class Budget {
  final int? id;
  final double montant;
  final String mois;

  Budget({this.id, required this.montant, required this.mois});

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'],
      montant: json['montant'] != null ? (json['montant'] as num).toDouble() : 0.0,
      mois: json['mois'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'montant': montant,
      'mois': mois,
    };
  }
}

// ════════════════════════════════════════════════════════════
// MODÈLE DASHBOARD
// ════════════════════════════════════════════════════════════
class Dashboard {
  final double solde;
  final double totalRevenus;
  final double totalDepenses;
  final double budgetMensuel;
  final double budgetRestant;
  final bool budgetDepasse;
  final List<Transaction> derniereTransactions;
  final Map<String, double> depensesParCategorie;
  final Map<String, double> revenusParCategorie;

  Dashboard({
    required this.solde,
    required this.totalRevenus,
    required this.totalDepenses,
    required this.budgetMensuel,
    required this.budgetRestant,
    required this.budgetDepasse,
    required this.derniereTransactions,
    required this.depensesParCategorie,
    required this.revenusParCategorie,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      solde: (json['solde'] as num?)?.toDouble() ?? 0.0,
      totalRevenus: (json['totalRevenus'] as num?)?.toDouble() ?? 0.0,
      totalDepenses: (json['totalDepenses'] as num?)?.toDouble() ?? 0.0,
      budgetMensuel: (json['budgetMensuel'] as num?)?.toDouble() ?? 0.0,
      budgetRestant: (json['budgetRestant'] as num?)?.toDouble() ?? 0.0,
      budgetDepasse: json['budgetDepasse'] ?? false,
      derniereTransactions: (json['derniereTransactions'] as List?)
              ?.map((t) => Transaction.fromJson(t))
              .toList() ?? [],
      depensesParCategorie: (json['depensesParCategorie'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toDouble())) ?? {},
      revenusParCategorie: (json['revenusParCategorie'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toDouble())) ?? {},
    );
  }

  double get pourcentageBudget {
    if (budgetMensuel <= 0) return 0;
    return (totalDepenses / budgetMensuel * 100).clamp(0, 100);
  }
}

// ════════════════════════════════════════════════════════════
// MODÈLE PROFILE
// ════════════════════════════════════════════════════════════
class UserProfile {
  final String nom;
  final String email;
  final DateTime dateInscription;
  final double totalRevenus;
  final double totalDepenses;
  final double budgetActuel;

  UserProfile({
    required this.nom,
    required this.email,
    required this.dateInscription,
    required this.totalRevenus,
    required this.totalDepenses,
    required this.budgetActuel,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      nom: json['nom'] ?? '...',
      email: json['email'] ?? '...',
      dateInscription: json['dateInscription'] != null 
          ? DateTime.parse(json['dateInscription']) 
          : DateTime.now(),
      totalRevenus: (json['totalRevenus'] as num?)?.toDouble() ?? 0.0,
      totalDepenses: (json['totalDepenses'] as num?)?.toDouble() ?? 0.0,
      budgetActuel: (json['budgetActuel'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
