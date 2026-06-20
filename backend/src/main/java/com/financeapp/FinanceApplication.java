package com.financeapp;

import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.UtilisateurRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * Point d'entrée principal de l'application Finance Étudiant.
 * Initialise la base de données avec un compte administrateur par défaut.
 */
@SpringBootApplication
public class FinanceApplication {

    public static void main(String[] args) {
        SpringApplication.run(FinanceApplication.class, args);
        System.out.println("╔══════════════════════════════════════════╗");
        System.out.println("║   Finance Étudiant - Serveur démarré      ║");
        System.out.println("║   http://localhost:8080                    ║");
        System.out.println("╚══════════════════════════════════════════╝");
    }

    /**
     * Crée automatiquement le compte administrateur par défaut au démarrage.
     * Email: admin@gmail.com | Mot de passe: 123456
     */
    @Bean
    CommandLineRunner initDatabase(UtilisateurRepository utilisateurRepository,
                                   PasswordEncoder passwordEncoder) {
        return args -> {
            // Créer l'admin si inexistant
            if (!utilisateurRepository.existsByEmail("admin@gmail.com")) {
                Utilisateur admin = new Utilisateur();
                admin.setNom("admin");
                admin.setEmail("admin@gmail.com");
                admin.setMotDePasse(passwordEncoder.encode("123456"));
                admin.setRole("ADMIN");
                // Compte admin pré-créé : pas de processus d'inscription par email,
                // donc on le marque directement comme vérifié pour ne pas le
                // bloquer derrière la vérification OTP.
                admin.setVerified(true);
                utilisateurRepository.save(admin);
                System.out.println("✅ Compte administrateur créé : admin@gmail.com / 123456");
            } else {
                System.out.println("ℹ️  Compte administrateur déjà existant");
            }
        };
    }
}