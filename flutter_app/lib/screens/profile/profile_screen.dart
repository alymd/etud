import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profile = authProvider.profile;
    final isLoading = authProvider.isLoading;
    final erreur = authProvider.erreur;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
      ),
      body: isLoading && profile == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => authProvider.loadProfile(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    if (erreur != null && profile == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Erreur : $erreur',
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ),
                    _buildHeader(profile),
                    const SizedBox(height: 24),
                    _buildStats(profile),
                    const SizedBox(height: 24),
                    _buildActions(context, profile),
                    const SizedBox(height: 24),
                    _buildDangerZone(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader(dynamic profile) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: const Icon(Icons.person_rounded, size: 50, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        Text(
          profile?.nom ?? '...',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          profile?.email ?? '...',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (profile != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Membre depuis : ${DateFormat('dd MMMM yyyy', 'fr_FR').format(profile.dateInscription)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ),
      ],
    );
  }

  Widget _buildStats(dynamic profile) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStatRow('Revenus totaux', '${profile?.totalRevenus.toStringAsFixed(2) ?? "0.00"} €', AppColors.revenu),
            const Divider(height: 24),
            _buildStatRow('Dépenses totales', '${profile?.totalDepenses.toStringAsFixed(2) ?? "0.00"} €', AppColors.depense),
            const Divider(height: 24),
            _buildStatRow('Budget actuel', '${profile?.budgetActuel.toStringAsFixed(2) ?? "0.00"} €', AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, dynamic profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Paramètres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildActionTile(
          icon: Icons.edit_rounded,
          title: 'Modifier les informations',
          onTap: () => _showEditInfoDialog(context, profile),
        ),
        _buildActionTile(
          icon: Icons.lock_rounded,
          title: 'Changer le mot de passe',
          onTap: () => _showChangePasswordDialog(context),
        ),
        _buildActionTile(
          icon: Icons.logout_rounded,
          title: 'Se déconnecter',
          color: AppColors.warning,
          onTap: () => _showLogoutConfirmation(context),
        ),
      ],
    );
  }

  Widget _buildActionTile({required IconData icon, required String title, required VoidCallback onTap, Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(title, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Zone de danger', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.danger)),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.delete_forever_rounded, color: AppColors.danger),
          title: const Text('Supprimer mon compte', style: TextStyle(color: AppColors.danger)),
          onTap: () => _showDeleteAccountDialog(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: AppColors.danger.withOpacity(0.05),
        ),
      ],
    );
  }

  void _showEditInfoDialog(BuildContext context, dynamic profile) {
    final nomController = TextEditingController(text: profile?.nom);
    final emailController = TextEditingController(text: profile?.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier les informations'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(label: 'Nom complet', controller: nomController, prefixIcon: Icons.person_rounded),
            const SizedBox(height: 16),
            CustomTextField(label: 'Adresse email', controller: emailController, prefixIcon: Icons.email_rounded, keyboardType: TextInputType.emailAddress),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              bool success = true;
              
              if (nomController.text != profile?.nom) {
                success = await auth.updateName(nomController.text);
              }
              
              if (success && emailController.text != profile?.email) {
                success = await auth.requestEmailUpdate(emailController.text);
                if (success && mounted) {
                  Navigator.pop(context);
                  _showOtpVerificationDialog(context, emailController.text);
                  return;
                }
              }
              
              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informations mises à jour')));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.erreur ?? 'Une erreur est survenue')));
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showOtpVerificationDialog(BuildContext context, String newEmail) {
    final otpController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Vérification de l\'email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Un code a été envoyé à $newEmail'),
            const SizedBox(height: 16),
            CustomTextField(label: 'Code OTP', controller: otpController, prefixIcon: Icons.vibration_rounded, keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final success = await auth.confirmEmailUpdate(otpController.text);
              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email mis à jour avec succès')));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.erreur ?? 'Code incorrect')));
              }
            },
            child: const Text('Vérifier'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer le mot de passe'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(label: 'Ancien mot de passe', controller: oldController, prefixIcon: Icons.lock_outline_rounded, obscureText: true),
              const SizedBox(height: 16),
              CustomTextField(label: 'Nouveau mot de passe', controller: newController, prefixIcon: Icons.lock_rounded, obscureText: true),
              const SizedBox(height: 16),
              CustomTextField(label: 'Confirmer le nouveau mot de passe', controller: confirmController, prefixIcon: Icons.lock_rounded, obscureText: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (newController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Les mots de passe ne correspondent pas')));
                return;
              }
              final auth = context.read<AuthProvider>();
              final success = await auth.changePassword(oldController.text, newController.text, confirmController.text);
              if (success && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mot de passe mis à jour')));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.erreur ?? 'Erreur lors du changement')));
              }
            },
            child: const Text('Changer'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer mon compte', style: TextStyle(color: AppColors.danger)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Cette action est irréversible. Toutes vos données seront supprimées.'),
            const SizedBox(height: 16),
            CustomTextField(label: 'Confirmez avec votre mot de passe', controller: passController, prefixIcon: Icons.lock_rounded, obscureText: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final success = await auth.deleteAccount(passController.text);
              if (success && mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte supprimé')));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.erreur ?? 'Mot de passe incorrect')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
