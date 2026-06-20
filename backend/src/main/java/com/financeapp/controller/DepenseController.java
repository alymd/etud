package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.TransactionDTO;
import com.financeapp.entity.Depense;
import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.DepenseRepository;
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
 * Contrôleur REST pour la gestion des dépenses.
 * GET/POST/PUT/DELETE /api/depenses
 */
@RestController
@RequestMapping("/api/depenses")
@CrossOrigin(origins = "*")
public class DepenseController {

    @Autowired
    private DepenseRepository depenseRepository;

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private JwtUtil jwtUtil;

    // ────────────────────────────────────────────────────────
    // GET /api/depenses - Liste toutes les dépenses de l'utilisateur
    // ────────────────────────────────────────────────────────
    @GetMapping
    public ResponseEntity<List<TransactionDTO>> getDepenses(
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        List<TransactionDTO> depenses = depenseRepository
                .findByUtilisateurIdOrderByDateDesc(userId)
                .stream()
                .map(this::toDTO)
                .collect(Collectors.toList());

        return ResponseEntity.ok(depenses);
    }

    // ────────────────────────────────────────────────────────
    // POST /api/depenses - Ajouter une dépense
    // ────────────────────────────────────────────────────────
    @PostMapping
    public ResponseEntity<TransactionDTO> addDepense(
            @Valid @RequestBody TransactionDTO dto,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        Utilisateur utilisateur = utilisateurRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));

        Depense depense = new Depense();
        depense.setMontant(dto.getMontant());
        depense.setCategorie(dto.getCategorie());
        depense.setDescription(dto.getDescription());
        depense.setDate(dto.getDate());
        depense.setUtilisateur(utilisateur);

        Depense saved = depenseRepository.save(depense);
        return ResponseEntity.status(HttpStatus.CREATED).body(toDTO(saved));
    }

    // ────────────────────────────────────────────────────────
    // PUT /api/depenses/{id} - Modifier une dépense
    // ────────────────────────────────────────────────────────
    @PutMapping("/{id}")
    public ResponseEntity<?> updateDepense(
            @PathVariable Long id,
            @Valid @RequestBody TransactionDTO dto,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        return depenseRepository.findById(id)
                .map(depense -> {
                    if (!depense.getUtilisateur().getId().equals(userId)) {
                        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                                .body(Map.of("message", "Accès refusé"));
                    }
                    depense.setMontant(dto.getMontant());
                    depense.setCategorie(dto.getCategorie());
                    depense.setDescription(dto.getDescription());
                    depense.setDate(dto.getDate());
                    return ResponseEntity.ok((Object) toDTO(depenseRepository.save(depense)));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // ────────────────────────────────────────────────────────
    // DELETE /api/depenses/{id} - Supprimer une dépense
    // ────────────────────────────────────────────────────────
    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteDepense(
            @PathVariable Long id,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        return depenseRepository.findById(id)
                .map(depense -> {
                    if (!depense.getUtilisateur().getId().equals(userId)) {
                        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                                .body(Map.of("message", "Accès refusé"));
                    }
                    depenseRepository.delete(depense);
                    return ResponseEntity.ok(Map.of("message", "Dépense supprimée avec succès"));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    private Long extractUserId(String authHeader) {
        return jwtUtil.extractUserId(authHeader.substring(7));
    }

    private TransactionDTO toDTO(Depense depense) {
        TransactionDTO dto = new TransactionDTO();
        dto.setId(depense.getId());
        dto.setMontant(depense.getMontant());
        dto.setCategorie(depense.getCategorie());
        dto.setDescription(depense.getDescription());
        dto.setDate(depense.getDate());
        return dto;
    }
}
