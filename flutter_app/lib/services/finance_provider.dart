// lib/services/finance_provider.dart
// Provider pour la gestion des données financières (revenus, dépenses, budget, dashboard)

import 'package:flutter/material.dart';
import '../models/models.dart';
import 'api_service.dart';

class FinanceProvider extends ChangeNotifier {
  Dashboard? _dashboard;
  List<Transaction> _revenus = [];
  List<Transaction> _depenses = [];
  Budget? _budget;

  bool _loadingDashboard = false;
  bool _loadingRevenus = false;
  bool _loadingDepenses = false;
  String? _erreur;

  // Getters
  Dashboard? get dashboard => _dashboard;
  List<Transaction> get revenus => _revenus;
  List<Transaction> get depenses => _depenses;
  Budget? get budget => _budget;
  bool get loadingDashboard => _loadingDashboard;
  bool get loadingRevenus => _loadingRevenus;
  bool get loadingDepenses => _loadingDepenses;
  String? get erreur => _erreur;

  // ──────────────────────────────────────────────────────────
  // DASHBOARD
  // ──────────────────────────────────────────────────────────

  Future<void> loadDashboard() async {
    _loadingDashboard = true;
    _erreur = null;
    notifyListeners();

    try {
      _dashboard = await ApiService.getDashboard();
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _loadingDashboard = false;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────────────────
  // REVENUS
  // ──────────────────────────────────────────────────────────

  Future<void> loadRevenus() async {
    _loadingRevenus = true;
    notifyListeners();
    try {
      _revenus = await ApiService.getRevenus();
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _loadingRevenus = false;
      notifyListeners();
    }
  }

  Future<bool> addRevenu(Transaction transaction) async {
    try {
      final nouveau = await ApiService.addRevenu(transaction);
      _revenus.insert(0, nouveau);
      await loadDashboard(); // Mettre à jour les stats
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRevenu(Transaction transaction) async {
    try {
      final updated = await ApiService.updateRevenu(transaction);
      final index = _revenus.indexWhere((r) => r.id == transaction.id);
      if (index != -1) _revenus[index] = updated;
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRevenu(int id) async {
    try {
      await ApiService.deleteRevenu(id);
      _revenus.removeWhere((r) => r.id == id);
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ──────────────────────────────────────────────────────────
  // DÉPENSES
  // ──────────────────────────────────────────────────────────

  Future<void> loadDepenses() async {
    _loadingDepenses = true;
    notifyListeners();
    try {
      _depenses = await ApiService.getDepenses();
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _loadingDepenses = false;
      notifyListeners();
    }
  }

  Future<bool> addDepense(Transaction transaction) async {
    try {
      final nouveau = await ApiService.addDepense(transaction);
      _depenses.insert(0, nouveau);
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDepense(Transaction transaction) async {
    try {
      final updated = await ApiService.updateDepense(transaction);
      final index = _depenses.indexWhere((d) => d.id == transaction.id);
      if (index != -1) _depenses[index] = updated;
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDepense(int id) async {
    try {
      await ApiService.deleteDepense(id);
      _depenses.removeWhere((d) => d.id == id);
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ──────────────────────────────────────────────────────────
  // BUDGET
  // ──────────────────────────────────────────────────────────

  Future<void> loadBudget() async {
    try {
      _budget = await ApiService.getBudget();
    } catch (e) {
      _erreur = e.toString();
    }
    notifyListeners();
  }

  Future<bool> saveBudget(Budget budget) async {
    try {
      _budget = await ApiService.saveBudget(budget);
      await loadDashboard();
      notifyListeners();
      return true;
    } catch (e) {
      _erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearErreur() {
    _erreur = null;
    notifyListeners();
  }
}
