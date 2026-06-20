package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.VerifyOtpRequest;
import com.financeapp.dto.profile.*;
import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.BudgetRepository;
import com.financeapp.repository.DepenseRepository;
import com.financeapp.repository.RevenuRepository;
import com.financeapp.repository.UtilisateurRepository;
import com.financeapp.repository.VerificationCodeRepository;
import com.financeapp.service.OtpService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Map;

@RestController
@RequestMapping("/api/profile")
@CrossOrigin(origins = "*")
public class ProfileController {

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private RevenuRepository revenuRepository;

    @Autowired
    private DepenseRepository depenseRepository;

    @Autowired
    private BudgetRepository budgetRepository;

    @Autowired
    private VerificationCodeRepository verificationCodeRepository;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private OtpService otpService;

    @GetMapping
    public ResponseEntity<ProfileResponse> getProfile(@RequestHeader("Authorization") String authHeader) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();

        BigDecimal totalRevenus = revenuRepository.sumMontantByUtilisateurId(userId);
        if (totalRevenus == null) totalRevenus = BigDecimal.ZERO;
        
        BigDecimal totalDepenses = depenseRepository.sumMontantByUtilisateurId(userId);
        if (totalDepenses == null) totalDepenses = BigDecimal.ZERO;

        String moisCourant = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM"));
        BigDecimal budgetActuel = budgetRepository.findByUtilisateurIdAndMois(userId, moisCourant)
                .map(b -> b.getMontant())
                .orElse(BigDecimal.ZERO);

        String dateStr = user.getDateInscription() != null 
            ? user.getDateInscription().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME)
            : java.time.LocalDateTime.now().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME);

        ProfileResponse response = new ProfileResponse(
                user.getNom(),
                user.getEmail(),
                dateStr,
                totalRevenus,
                totalDepenses,
                budgetActuel
        );
        return ResponseEntity.ok(response);
    }

    @PutMapping("/update-name")
    @Transactional
    public ResponseEntity<?> updateName(@RequestHeader("Authorization") String authHeader,
                                      @Valid @RequestBody UpdateNameRequest request) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();
        user.setNom(request.getNom());
        utilisateurRepository.saveAndFlush(user);
        return ResponseEntity.ok(Map.of("message", "Nom mis à jour avec succès", "nom", user.getNom()));
    }

    @PutMapping("/update-email")
    public ResponseEntity<?> updateEmail(@RequestHeader("Authorization") String authHeader,
                                       @Valid @RequestBody UpdateEmailRequest request) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();
        
        if (utilisateurRepository.existsByEmail(request.getEmail()) && !user.getEmail().equals(request.getEmail())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "Cet email est déjà utilisé"));
        }
        
        otpService.generateAndSendOtp(request.getEmail(), user.getNom());
        return ResponseEntity.ok(Map.of(
            "message", "Un code de vérification a été envoyé à votre nouvelle adresse email",
            "email", request.getEmail()
        ));
    }

    @PostMapping("/verify-email-otp")
    @Transactional
    public ResponseEntity<?> verifyEmailOtp(@RequestHeader("Authorization") String authHeader,
                                          @Valid @RequestBody VerifyOtpRequest request) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();
        
        OtpService.OtpResult result = otpService.verifyOtp(request.getEmail(), request.getOtp());
        if (result == OtpService.OtpResult.VALID) {
            user.setEmail(request.getEmail());
            utilisateurRepository.saveAndFlush(user);
            return ResponseEntity.ok(Map.of("message", "Email mis à jour avec succès", "email", user.getEmail()));
        } else {
            String message = switch (result) {
                case EXPIRED -> "Code expiré";
                case NOT_FOUND -> "Aucun code trouvé";
                default -> "Code incorrect";
            };
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", message));
        }
    }

    @PutMapping("/change-password")
    @Transactional
    public ResponseEntity<?> changePassword(@RequestHeader("Authorization") String authHeader,
                                          @Valid @RequestBody ChangePasswordRequest request) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();
        
        if (!passwordEncoder.matches(request.getAncienMotDePasse(), user.getMotDePasse())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "L'ancien mot de passe est incorrect"));
        }
        
        if (!request.getNouveauMotDePasse().equals(request.getConfirmationMotDePasse())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "La confirmation ne correspond pas au nouveau mot de passe"));
        }
        
        user.setMotDePasse(passwordEncoder.encode(request.getNouveauMotDePasse()));
        utilisateurRepository.saveAndFlush(user);
        return ResponseEntity.ok(Map.of("message", "Mot de passe mis à jour avec succès"));
    }

    @PostMapping("/delete-account")
    @Transactional
    public ResponseEntity<?> deleteAccount(@RequestHeader("Authorization") String authHeader,
                                         @Valid @RequestBody DeleteAccountRequest request) {
        Long userId = extractUserId(authHeader);
        Utilisateur user = utilisateurRepository.findById(userId).orElseThrow();
        
        if (!passwordEncoder.matches(request.getMotDePasse(), user.getMotDePasse())) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("message", "Mot de passe incorrect"));
        }
        
        var codes = verificationCodeRepository.findAllByEmail(user.getEmail());
        verificationCodeRepository.deleteAll(codes);
        
        utilisateurRepository.delete(user);
        return ResponseEntity.ok(Map.of("message", "Compte supprimé avec succès"));
    }

    @PostMapping("/logout")
    public ResponseEntity<?> logout() {
        return ResponseEntity.ok(Map.of("message", "Déconnexion réussie"));
    }

    private Long extractUserId(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new RuntimeException("Token manquant");
        }
        String token = authHeader.substring(7);
        return jwtUtil.extractUserId(token);
    }
}
