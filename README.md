# 💰 Finance Étudiant — Application Mobile de Gestion Financière

Application mobile Flutter + Spring Boot + MySQL pour aider les étudiants à gérer
leurs finances personnelles : revenus, dépenses, budget mensuel et statistiques visuelles.

---

## 🏗️ Architecture Globale

```
Flutter App (Mobile)
       ↓  HTTP REST (JSON)
Spring Boot 3 (Java 17)
       ↓  Spring Data JPA
MySQL (XAMPP)
```

---

## 📁 Structure du Projet

```
financeapp/
├── backend/                         ← Spring Boot
│   ├── pom.xml
│   └── src/main/
│       ├── java/com/financeapp/
│       │   ├── FinanceApplication.java
│       │   ├── config/
│       │   │   ├── SecurityConfig.java       ← Spring Security + CORS
│       │   │   ├── JwtUtil.java              ← Génération/validation JWT
│       │   │   ├── JwtAuthenticationFilter.java
│       │   │   └── CustomUserDetailsService.java
│       │   ├── controller/
│       │   │   ├── AuthController.java       ← POST /api/auth/register|login
│       │   │   ├── DashboardController.java  ← GET /api/dashboard
│       │   │   ├── RevenuController.java     ← CRUD /api/revenus
│       │   │   ├── DepenseController.java    ← CRUD /api/depenses
│       │   │   └── BudgetController.java     ← GET/POST /api/budget
│       │   ├── entity/
│       │   │   ├── Utilisateur.java
│       │   │   ├── Revenu.java
│       │   │   ├── Depense.java
│       │   │   └── Budget.java
│       │   ├── dto/
│       │   │   ├── RegisterRequest.java
│       │   │   ├── LoginRequest.java
│       │   │   ├── AuthResponse.java
│       │   │   ├── TransactionDTO.java
│       │   │   ├── BudgetDTO.java
│       │   │   └── DashboardDTO.java
│       │   └── repository/
│       │       ├── UtilisateurRepository.java
│       │       ├── RevenuRepository.java
│       │       ├── DepenseRepository.java
│       │       └── BudgetRepository.java
│       └── resources/
│           └── application.properties
│
└── flutter_app/                     ← Flutter
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── models/models.dart
        ├── services/
        │   ├── api_service.dart          ← Appels HTTP centralisés
        │   ├── auth_provider.dart        ← Session utilisateur
        │   └── finance_provider.dart     ← Données financières
        ├── screens/
        │   ├── splash_screen.dart
        │   ├── home_screen.dart          ← Navigation principale
        │   ├── dashboard_screen.dart     ← Tableau de bord
        │   ├── revenus_screen.dart
        │   ├── depenses_screen.dart
        │   ├── budget_screen.dart
        │   ├── stats_screen.dart         ← Graphiques fl_chart
        │   └── auth/
        │       ├── login_screen.dart
        │       └── register_screen.dart
        ├── widgets/
        │   ├── custom_text_field.dart
        │   ├── custom_button.dart
        │   ├── stat_card.dart
        │   ├── transaction_tile.dart
        │   └── transaction_form.dart
        └── utils/
            └── constants.dart            ← Couleurs, thème, catégories
```

---

## 🗄️ Base de Données MySQL

Spring Boot crée automatiquement les tables via JPA (`ddl-auto=update`).

### Tables créées automatiquement

```sql
-- Table utilisateurs
CREATE TABLE utilisateurs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    mot_de_passe VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'USER'
);

-- Table revenus
CREATE TABLE revenus (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL,
    montant DECIMAL(10,2) NOT NULL,
    categorie VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    date DATE NOT NULL,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id)
);

-- Table depenses
CREATE TABLE depenses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL,
    montant DECIMAL(10,2) NOT NULL,
    categorie VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    date DATE NOT NULL,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id)
);

-- Table budgets
CREATE TABLE budgets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL,
    montant DECIMAL(10,2) NOT NULL,
    mois VARCHAR(7) NOT NULL,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id)
);
```

---

## 🚀 Installation et Démarrage

### Étape 1 — Démarrer MySQL avec XAMPP

1. Ouvrir **XAMPP Control Panel**
2. Cliquer **Start** sur **Apache** et **MySQL**
3. Ouvrir **phpMyAdmin** : http://localhost/phpmyadmin
4. Créer une base de données : `finance_etudiant`
   - Clic sur **Nouvelle base de données**
   - Nom : `finance_etudiant`
   - Encodage : `utf8mb4_general_ci`
   - Cliquer **Créer**

> ℹ️ Spring Boot crée les tables automatiquement au premier démarrage.

---

### Étape 2 — Configurer Spring Boot

Ouvrir `backend/src/main/resources/application.properties` :

```properties
# URL MySQL (XAMPP par défaut)
spring.datasource.url=jdbc:mysql://localhost:3306/finance_etudiant?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
spring.datasource.username=root
spring.datasource.password=        ← Laisser vide pour XAMPP par défaut

# Si vous avez un mot de passe MySQL :
# spring.datasource.password=votre_mot_de_passe
```

---

### Étape 3 — Lancer le Backend Spring Boot

**Option A — Via Maven (ligne de commande) :**
```bash
cd backend
mvn spring-boot:run
```

**Option B — Via IntelliJ IDEA :**
1. Ouvrir le dossier `backend` dans IntelliJ
2. Attendre l'indexation Maven
3. Ouvrir `FinanceApplication.java`
4. Cliquer sur le bouton ▶️ vert
5. Vérifier dans la console : `Finance Étudiant - Serveur démarré`

**Option C — Via Eclipse :**
1. `File > Import > Existing Maven Projects`
2. Sélectionner le dossier `backend`
3. Clic droit sur le projet > `Run As > Spring Boot App`

**Vérification :**
```
╔══════════════════════════════════════════╗
║   Finance Étudiant - Serveur démarré      ║
║   http://localhost:8080                    ║
╚══════════════════════════════════════════╝
✅ Compte administrateur créé : admin@gmail.com / 123456
```

---

### Étape 4 — Configurer Flutter

Ouvrir `flutter_app/lib/utils/constants.dart` :

```dart
// Pour Android Emulator (émulateur Android utilise 10.0.2.2)
const String kBaseUrl = 'http://10.0.2.2:8080/api';

// Pour appareil physique Android/iOS :
// Remplacer par l'adresse IP de votre PC sur le réseau local
// const String kBaseUrl = 'http://192.168.1.100:8080/api';
// Trouver votre IP : ipconfig (Windows) ou ifconfig (Mac/Linux)
```

---

### Étape 5 — Lancer l'Application Flutter

```bash
cd flutter_app

# Installer les dépendances
flutter pub get

# Lancer sur émulateur Android
flutter run

# Lancer sur appareil physique
flutter run --release
```

**Si erreur de locale (intl) :**
```bash
flutter pub add intl
```

**Si erreur d'émulateur :**
1. Ouvrir Android Studio > AVD Manager
2. Créer un émulateur (Pixel 6, API 33+)
3. Lancer l'émulateur
4. Relancer `flutter run`

---

## 🔑 API REST — Endpoints

### Authentification (public)
| Méthode | URL | Description |
|---------|-----|-------------|
| POST | `/api/auth/register` | Inscription |
| POST | `/api/auth/login` | Connexion → retourne JWT |

### Requêtes protégées (JWT requis)
Ajouter l'en-tête : `Authorization: Bearer <token>`

| Méthode | URL | Description |
|---------|-----|-------------|
| GET | `/api/dashboard` | Statistiques complètes |
| GET | `/api/revenus` | Liste des revenus |
| POST | `/api/revenus` | Ajouter un revenu |
| PUT | `/api/revenus/{id}` | Modifier un revenu |
| DELETE | `/api/revenus/{id}` | Supprimer un revenu |
| GET | `/api/depenses` | Liste des dépenses |
| POST | `/api/depenses` | Ajouter une dépense |
| PUT | `/api/depenses/{id}` | Modifier une dépense |
| DELETE | `/api/depenses/{id}` | Supprimer une dépense |
| GET | `/api/budget` | Budget du mois courant |
| POST | `/api/budget` | Créer/modifier un budget |

### Exemples de requêtes (Postman/curl)

**Connexion :**
```json
POST http://localhost:8080/api/auth/login
{
  "email": "admin@gmail.com",
  "motDePasse": "123456"
}
```

**Ajouter un revenu :**
```json
POST http://localhost:8080/api/revenus
Authorization: Bearer eyJhbGc...
{
  "montant": 5000.00,
  "categorie": "Bourse",
  "description": "Bourse universitaire mensuelle",
  "date": "2024-01-15"
}
```

**Définir un budget :**
```json
POST http://localhost:8080/api/budget
Authorization: Bearer eyJhbGc...
{
  "montant": 1000.00,
  "mois": "2024-01"
}
```

---

## 👤 Compte Administrateur par Défaut

| Champ | Valeur |
|-------|--------|
| Nom | admin |
| Email | admin@gmail.com |
| Mot de passe | 123456 |
| Rôle | ADMIN |

> Créé automatiquement au premier démarrage du serveur.

---

## 🎨 Design & Interface

- **Style :** Soft UI Evolution — Fintech moderne
- **Couleur principale :** Indigo (#4F46E5)
- **Revenus :** Vert émeraude (#10B981)
- **Dépenses :** Rouge (#EF4444)
- **Navigation :** Bottom Navigation Bar (5 onglets)
- **Graphiques :** fl_chart — Camembert + Barres
- **Animations :** 150–300ms, ease-out

---

## 📱 Fonctionnalités

- ✅ Inscription / Connexion / Déconnexion
- ✅ Session persistante (token JWT stocké localement)
- ✅ Tableau de bord avec solde, totaux, budget
- ✅ Alerte rouge si budget dépassé
- ✅ Barre de progression du budget
- ✅ CRUD complet revenus et dépenses
- ✅ Budget mensuel configurable
- ✅ Graphique camembert dépenses par catégorie
- ✅ Graphique barres revenus vs dépenses
- ✅ Pull-to-refresh sur toutes les listes
- ✅ Validation complète des formulaires
- ✅ Snackbar pour tous les retours utilisateur
- ✅ Écran de chargement animé

---

## ⚠️ Résolution des Problèmes Courants

**Erreur : `Connection refused` dans Flutter**
→ Vérifiez que Spring Boot est bien démarré sur le port 8080.
→ Vérifiez l'URL dans `constants.dart` (10.0.2.2 pour émulateur).

**Erreur : `Access denied for user 'root'@'localhost'`**
→ Vérifiez le mot de passe MySQL dans `application.properties`.

**Erreur : `Table doesn't exist`**
→ Changez `spring.jpa.hibernate.ddl-auto=create` pour le premier démarrage, puis repassez à `update`.

**Erreur : `CORS policy`**
→ Le `SecurityConfig.java` autorise toutes les origines (`*`). Si le problème persiste, redémarrez Spring Boot.

**Flutter : `locale not found`**
→ Ajoutez dans `main.dart` :
```dart
import 'package:intl/date_symbol_data_local.dart';
// Dans main() :
await initializeDateFormatting('fr_FR', null);
```
