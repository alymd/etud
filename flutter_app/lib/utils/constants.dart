// lib/utils/constants.dart
// Constantes globales : couleurs, thème, API URL

import 'package:flutter/material.dart';

// ════════════════════════════════════════════════════════════
// CONFIGURATION API
// Android Emulator → utiliser 10.0.2.2 pour accéder à localhost
// Appareil physique → utiliser l'IP locale de votre PC (ex: 192.168.1.x)
// ════════════════════════════════════════════════════════════
const String kBaseUrl = 'http://10.0.2.2:8080/api';
// const String kBaseUrl = 'http://192.168.1.100:8080/api'; // ← Pour appareil physique

// ════════════════════════════════════════════════════════════
// PALETTE DE COULEURS — Finance Étudiant
// Style: Soft UI Evolution + Fintech moderne
// Couleur principale: Bleu indigo professionnel
// ════════════════════════════════════════════════════════════
class AppColors {
  // Couleurs primaires
  static const Color primary = Color(0xFF2563EB);        // Bleu
  static const Color primaryDark = Color(0xFF1E40AF);    // Bleu foncé
  static const Color primaryLight = Color(0xFF60A5FA);   // Bleu clair

  // Couleurs sémantiques
  static const Color success = Color(0xFF10B981);        // Vert émeraude
  static const Color successLight = Color(0xFFD1FAE5);   // Vert clair
  static const Color danger = Color(0xFFEF4444);         // Rouge
  static const Color dangerLight = Color(0xFFFEE2E2);    // Rouge clair
  static const Color warning = Color(0xFFF59E0B);        // Orange
  static const Color warningLight = Color(0xFFFEF3C7);   // Orange clair

  // Revenus vs Dépenses
  static const Color revenu = Color(0xFF10B981);
  static const Color depense = Color(0xFFEF4444);

  // Surfaces et backgrounds
  static const Color background = Color(0xFFF8F9FE);     // Gris très clair bleuté
  static const Color surface = Color(0xFFFFFFFF);        // Blanc
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Gris clair

  // Texte
  static const Color textPrimary = Color(0xFF1E293B);    // Slate 800
  static const Color textSecondary = Color(0xFF64748B);  // Slate 500
  static const Color textHint = Color(0xFF94A3B8);       // Slate 400

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF2563EB),
    Color(0xFF3B82F6),
  ];
  static const List<Color> successGradient = [
    Color(0xFF10B981),
    Color(0xFF059669),
  ];
  static const List<Color> dangerGradient = [
    Color(0xFFEF4444),
    Color(0xFFDC2626),
  ];

  // Couleurs des catégories (pour graphiques)
  static const List<Color> categoryColors = [
    Color(0xFF2563EB), // Bleu
    Color(0xFF10B981), // Vert
    Color(0xFFF59E0B), // Orange
    Color(0xFFEF4444), // Rouge
    Color(0xFF3B82F6), // Violet
    Color(0xFF06B6D4), // Cyan
    Color(0xFFEC4899), // Rose
    Color(0xFF84CC16), // Lime
  ];
}

// ════════════════════════════════════════════════════════════
// THÈME MATERIAL DESIGN
// ════════════════════════════════════════════════════════════
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Roboto',

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade100),
        ),
      ),

      // Boutons primaires
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),

      // Champs de texte
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// CATÉGORIES
// ════════════════════════════════════════════════════════════
class AppCategories {
  static const List<String> depenses = [
    'Nourriture',
    'Transport',
    'Internet',
    'Loisirs',
    'Éducation',
    'Logement',
    'Santé',
    'Vêtements',
    'Autres',
  ];

  static const List<String> revenus = [
    'Bourse',
    'Salaire',
    'Freelance',
    'Famille',
    'Remboursement',
    'Autres',
  ];

  static IconData getCategoryIcon(String categorie) {
    switch (categorie.toLowerCase()) {
      case 'nourriture': return Icons.restaurant_rounded;
      case 'transport': return Icons.directions_bus_rounded;
      case 'internet': return Icons.wifi_rounded;
      case 'loisirs': return Icons.sports_esports_rounded;
      case 'éducation': return Icons.school_rounded;
      case 'logement': return Icons.home_rounded;
      case 'santé': return Icons.local_hospital_rounded;
      case 'vêtements': return Icons.checkroom_rounded;
      case 'bourse': return Icons.account_balance_rounded;
      case 'salaire': return Icons.work_rounded;
      case 'freelance': return Icons.laptop_rounded;
      case 'famille': return Icons.family_restroom_rounded;
      case 'remboursement': return Icons.payment_rounded;
      default: return Icons.category_rounded;
    }
  }
}
