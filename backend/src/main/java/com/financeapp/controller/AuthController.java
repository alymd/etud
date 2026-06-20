package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.AuthResponse;
import com.financeapp.dto.LoginRequest;
import com.financeapp.dto.RegisterRequest;
import com.financeapp.dto.ResendOtpRequest;
import com.financeapp.dto.VerifyOtpRequest;
import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.UtilisateurRepository;
import com.financeapp.service.OtpService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private AuthenticationManager authenticationManager;

    @Autowired
    private OtpService otpService;


    @PostMapping("/register")
    public ResponseEntity<?> register(@Valid @RequestBody RegisterRequest request) {
        if (utilisateurRepository.existsByEmail(request.getEmail())) {
            return ResponseEntity
                    .status(HttpStatus.CONFLICT)
                    .body(Map.of("message", "Cet email est déjà utilisé"));
        }

        Utilisateur utilisateur = new Utilisateur();
        utilisateur.setNom(request.getNom());
        utilisateur.setEmail(request.getEmail());
        utilisateur.setMotDePasse(passwordEncoder.encode(request.getMotDePasse()));
        utilisateur.setRole("USER");
        utilisateur.setVerified(false);

        Utilisateur saved = utilisateurRepository.save(utilisateur);

        otpService.generateAndSendOtp(saved.getEmail(), saved.getNom());

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(Map.of(
                        "message", "Code de vérification envoyé à votre adresse email.",
                        "email", saved.getEmail()
                ));
    }

    @PostMapping("/verify-otp")
    public ResponseEntity<?> verifyOtp(@Valid @RequestBody VerifyOtpRequest request) {
        Utilisateur utilisateur = utilisateurRepository.findByEmail(request.getEmail())
                .orElse(null);

        if (utilisateur == null) {
            return ResponseEntity
                    .status(HttpStatus.NOT_FOUND)
                    .body(Map.of("message", "Aucun compte trouvé pour cet email"));
        }

        if (utilisateur.isVerified()) {
            return ResponseEntity.ok(Map.of("message", "Compte déjà vérifié avec succès."));
        }

        OtpService.OtpResult result = otpService.verifyOtp(request.getEmail(), request.getOtp());

        switch (result) {
            case VALID:
                utilisateur.setVerified(true);
                utilisateurRepository.save(utilisateur);

                // Générer le token JWT maintenant que le compte est vérifié
                String token = jwtUtil.generateToken(
                        utilisateur.getEmail(), utilisateur.getId(), utilisateur.getRole());

                return ResponseEntity.ok(
                        new AuthResponse(token, utilisateur.getId(), utilisateur.getNom(),
                                utilisateur.getEmail(), utilisateur.getRole()));

            case EXPIRED:
                return ResponseEntity
                        .status(HttpStatus.GONE)
                        .body(Map.of("message", "Code expiré. Veuillez demander un nouveau code."));

            case NOT_FOUND:
                return ResponseEntity
                        .status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Aucun code de vérification trouvé. Veuillez demander un nouveau code."));

            case INVALID:
            default:
                return ResponseEntity
                        .status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Code incorrect."));
        }
    }

    /**
     * POST /api/auth/resend-otp
     * Génère et envoie un nouveau code OTP pour un compte non encore vérifié.
     */
    @PostMapping("/resend-otp")
    public ResponseEntity<?> resendOtp(@Valid @RequestBody ResendOtpRequest request) {
        Utilisateur utilisateur = utilisateurRepository.findByEmail(request.getEmail())
                .orElse(null);

        if (utilisateur == null) {
            return ResponseEntity
                    .status(HttpStatus.NOT_FOUND)
                    .body(Map.of("message", "Aucun compte trouvé pour cet email"));
        }

        if (utilisateur.isVerified()) {
            return ResponseEntity.ok(Map.of("message", "Compte déjà vérifié avec succès."));
        }

        otpService.generateAndSendOtp(utilisateur.getEmail(), utilisateur.getNom());

        return ResponseEntity.ok(Map.of(
                "message", "Code de vérification envoyé à votre adresse email."
        ));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(
                            request.getEmail(), request.getMotDePasse())
            );
        } catch (BadCredentialsException e) {
            return ResponseEntity
                    .status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("message", "Email ou mot de passe incorrect"));
        }

        Utilisateur utilisateur = utilisateurRepository.findByEmail(request.getEmail())
                .orElseThrow();

        if (!utilisateur.isVerified()) {
            return ResponseEntity
                    .status(HttpStatus.FORBIDDEN)
                    .body(Map.of(
                            "message", "Veuillez vérifier votre adresse email avant de vous connecter.",
                            "email", utilisateur.getEmail(),
                            "verified", false
                    ));
        }

        String token = jwtUtil.generateToken(
                utilisateur.getEmail(), utilisateur.getId(), utilisateur.getRole());

        return ResponseEntity.ok(
                new AuthResponse(token, utilisateur.getId(), utilisateur.getNom(),
                        utilisateur.getEmail(), utilisateur.getRole()));
    }
}