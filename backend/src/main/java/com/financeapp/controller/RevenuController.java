package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.TransactionDTO;
import com.financeapp.entity.Revenu;
import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.RevenuRepository;
import com.financeapp.repository.UtilisateurRepository;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Contrôleur REST pour la gestion des revenus.
 * GET/POST/PUT/DELETE /api/revenus
 */
@RestController
@RequestMapping("/api/revenus")
@CrossOrigin(origins = "*")
public class RevenuController {

    @Autowired
    private RevenuRepository revenuRepository;

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private JwtUtil jwtUtil;

    // ────────────────────────────────────────────────────────
    // GET /api/revenus - Liste tous les revenus de l'utilisateur
    // ────────────────────────────────────────────────────────
    @GetMapping
    public ResponseEntity<List<TransactionDTO>> getRevenus(
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        List<TransactionDTO> revenus = revenuRepository
                .findByUtilisateurIdOrderByDateDesc(userId)
                .stream()
                .map(this::toDTO)
                .collect(Collectors.toList());

        return ResponseEntity.ok(revenus);
    }

    // ────────────────────────────────────────────────────────
    // POST /api/revenus - Ajouter un revenu
    // ────────────────────────────────────────────────────────
    @PostMapping
    public ResponseEntity<TransactionDTO> addRevenu(
            @Valid @RequestBody TransactionDTO dto,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        Utilisateur utilisateur = utilisateurRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));

        Revenu revenu = new Revenu();
        revenu.setMontant(dto.getMontant());
        revenu.setCategorie(dto.getCategorie());
        revenu.setDescription(dto.getDescription());
        revenu.setDate(dto.getDate());
        revenu.setUtilisateur(utilisateur);

        Revenu saved = revenuRepository.save(revenu);
        return ResponseEntity.status(HttpStatus.CREATED).body(toDTO(saved));
    }

    // ────────────────────────────────────────────────────────
    // PUT /api/revenus/{id} - Modifier un revenu
    // ────────────────────────────────────────────────────────
    @PutMapping("/{id}")
    public ResponseEntity<?> updateRevenu(
            @PathVariable Long id,
            @Valid @RequestBody TransactionDTO dto,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        return revenuRepository.findById(id)
                .map(revenu -> {
                    // Vérifier que le revenu appartient bien à cet utilisateur
                    if (!revenu.getUtilisateur().getId().equals(userId)) {
                        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                                .body(Map.of("message", "Accès refusé"));
                    }
                    revenu.setMontant(dto.getMontant());
                    revenu.setCategorie(dto.getCategorie());
                    revenu.setDescription(dto.getDescription());
                    revenu.setDate(dto.getDate());
                    return ResponseEntity.ok((Object) toDTO(revenuRepository.save(revenu)));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // ────────────────────────────────────────────────────────
    // DELETE /api/revenus/{id} - Supprimer un revenu
    // ────────────────────────────────────────────────────────
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteRevenu(
            @PathVariable Long id,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        return revenuRepository.findById(id)
                .map(revenu -> {
                    if (!revenu.getUtilisateur().getId().equals(userId)) {
                        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                                .body(Map.of("message", "Accès refusé"));
                    }
                    revenuRepository.delete(revenu);
                    return ResponseEntity.ok(Map.of("message", "Revenu supprimé avec succès"));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // ────────────────────────────────────────────────────────
    // Méthodes utilitaires
    // ────────────────────────────────────────────────────────
    private Long extractUserId(String authHeader) {
        return jwtUtil.extractUserId(authHeader.substring(7));
    }

    private TransactionDTO toDTO(Revenu revenu) {
        TransactionDTO dto = new TransactionDTO();
        dto.setId(revenu.getId());
        dto.setMontant(revenu.getMontant());
        dto.setCategorie(revenu.getCategorie());
        dto.setDescription(revenu.getDescription());
        dto.setDate(revenu.getDate());
        return dto;
    }
}
