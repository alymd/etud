// lib/services/auth_provider.dart
// Provider pour la gestion de l'authentification et de la session

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
  Utilisateur? _utilisateur;
  bool _isLoading = false;
  String? _erreur;

  /// Indique que la dernière tentative de connexion a échoué car le
  /// compte n'est pas encore vérifié (OTP). Permet à l'UI de rediriger
  /// l'utilisateur vers l'écran de vérification.
  bool _requiresVerification = false;
  String? _pendingEmail;

  Utilisateur? get utilisateur => _utilisateur;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _utilisateur != null;
  String? get erreur => _erreur;
  bool get requiresVerification => _requiresVerification;
  String? get pendingEmail => _pendingEmail;

  /// Initialise la session depuis les préférences locales au démarrage.
  Future<void> initSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final id = prefs.getInt('userId');
    final nom = prefs.getString('nom');
    final email = prefs.getString('email');
    final role = prefs.getString('role');

    if (token != null && id != null && nom != null && email != null) {
      _utilisateur = Utilisateur(
          id: id, nom: nom, email: email, role: role ?? 'USER', token: token);
      ApiService.setToken(token);
      notifyListeners();
    }
  }

  /// Connexion de l'utilisateur
  Future<bool> login(String email, String motDePasse) async {
    _isLoading = true;
    _erreur = null;
    _requiresVerification = false;
    notifyListeners();

    try {
      final data = await ApiService.login(email: email, motDePasse: motDePasse);
      await _saveSession(data);
      return true;
    } on ApiException catch (e) {
      _erreur = e.message;
      // Compte non vérifié : Spring Boot renvoie 403 avec verified=false
      if (e.statusCode == 403) {
        _requiresVerification = true;
        _pendingEmail = email;
      }
      return false;
    } catch (e) {
      _erreur = 'Impossible de se connecter au serveur. Vérifiez votre connexion.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Inscription d'un nouvel utilisateur.
  /// Ne connecte PAS automatiquement l'utilisateur : un code OTP est envoyé
  /// par email et doit être validé via [verifyOtp] avant de pouvoir se connecter.
  Future<bool> register(String nom, String email, String motDePasse) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();

    try {
      await ApiService.register(nom: nom, email: email, motDePasse: motDePasse);
      _pendingEmail = email;
      return true;
    } on ApiException catch (e) {
      _erreur = e.message;
      return false;
    } catch (e) {
      _erreur = 'Impossible de se connecter au serveur. Vérifiez votre connexion.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Vérifie le code OTP reçu par email. Si valide, connecte automatiquement
  /// l'utilisateur (le backend renvoie un token JWT).
  Future<bool> verifyOtp(String email, String otp) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();

    try {
      final data = await ApiService.verifyOtp(email: email, otp: otp);
      await _saveSession(data);
      _requiresVerification = false;
      return true;
    } on ApiException catch (e) {
      _erreur = e.message;
      return false;
    } catch (e) {
      _erreur = 'Impossible de se connecter au serveur. Vérifiez votre connexion.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Demande l'envoi d'un nouveau code OTP.
  Future<bool> resendOtp(String email) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();

    try {
      await ApiService.resendOtp(email: email);
      return true;
    } on ApiException catch (e) {
      _erreur = e.message;
      return false;
    } catch (e) {
      _erreur = 'Impossible de se connecter au serveur. Vérifiez votre connexion.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Déconnexion
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    ApiService.clearToken();
    _utilisateur = null;
    notifyListeners();
  }

  /// Sauvegarde la session (token + infos utilisateur)
  Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['token']);
    await prefs.setInt('userId', data['id']);
    await prefs.setString('nom', data['nom']);
    await prefs.setString('email', data['email']);
    await prefs.setString('role', data['role']);

    ApiService.setToken(data['token']);
    _utilisateur = Utilisateur.fromJson(data);
  }

  void clearErreur() {
    _erreur = null;
    _requiresVerification = false;
    notifyListeners();
  }

  // ──────────────────────────────────────────────────────────
  // GESTION DU PROFIL
  // ──────────────────────────────────────────────────────────
  UserProfile? _profile;
  UserProfile? get profile => _profile;

  Future<void> loadProfile() async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      _profile = await ApiService.getProfile();
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateName(String nom) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      await ApiService.updateName(nom);
      if (_utilisateur != null) {
        _utilisateur = Utilisateur(
          id: _utilisateur!.id,
          nom: nom,
          email: _utilisateur!.email,
          role: _utilisateur!.role,
          token: _utilisateur!.token,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('nom', nom);
      }
      await loadProfile();
      return true;
    } catch (e) {
      _erreur = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestEmailUpdate(String email) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      await ApiService.updateEmail(email);
      _pendingEmail = email;
      return true;
    } catch (e) {
      _erreur = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmEmailUpdate(String otp) async {
    if (_pendingEmail == null) return false;
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      await ApiService.verifyEmailOtp(_pendingEmail!, otp);
      if (_utilisateur != null) {
        _utilisateur = Utilisateur(
          id: _utilisateur!.id,
          nom: _utilisateur!.nom,
          email: _pendingEmail!,
          role: _utilisateur!.role,
          token: _utilisateur!.token,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('email', _pendingEmail!);
      }
      await loadProfile();
      _pendingEmail = null;
      return true;
    } catch (e) {
      _erreur = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword(String ancien, String nouveau, String confirmation) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      await ApiService.changePassword(ancien, nouveau, confirmation);
      return true;
    } catch (e) {
      _erreur = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteAccount(String motDePasse) async {
    _isLoading = true;
    _erreur = null;
    notifyListeners();
    try {
      await ApiService.deleteAccount(motDePasse);
      await logout();
      return true;
    } catch (e) {
      _erreur = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
