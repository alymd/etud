package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.BudgetDTO;
import com.financeapp.entity.Budget;
import com.financeapp.entity.Utilisateur;
import com.financeapp.repository.BudgetRepository;
import com.financeapp.repository.UtilisateurRepository;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Contrôleur REST pour la gestion du budget mensuel.
 * GET/POST /api/budget
 */
@RestController
@RequestMapping("/api/budget")
@CrossOrigin(origins = "*")
public class BudgetController {

    @Autowired
    private BudgetRepository budgetRepository;

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * GET /api/budget - Récupère le budget du mois courant.
     */
    @GetMapping
    public ResponseEntity<?> getBudget(
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        String moisCourant = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM"));

        return budgetRepository.findByUtilisateurIdAndMois(userId, moisCourant)
                .map(b -> ResponseEntity.ok(toDTO(b)))
                .orElse(ResponseEntity.ok(new BudgetDTO()));
    }

    /**
     * GET /api/budget/tous - Récupère tous les budgets de l'utilisateur.
     */
    @GetMapping("/tous")
    public ResponseEntity<List<BudgetDTO>> getTousBudgets(
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        List<BudgetDTO> budgets = budgetRepository
                .findByUtilisateurIdOrderByMoisDesc(userId)
                .stream()
                .map(this::toDTO)
                .collect(Collectors.toList());

        return ResponseEntity.ok(budgets);
    }

    /**
     * POST /api/budget - Créer ou mettre à jour le budget d'un mois.
     * Si un budget existe déjà pour ce mois, il est mis à jour.
     */
    @PostMapping
    public ResponseEntity<BudgetDTO> saveBudget(
            @Valid @RequestBody BudgetDTO dto,
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserId(authHeader);
        Utilisateur utilisateur = utilisateurRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));

        // Recherche d'un budget existant pour ce mois
        Budget budget = budgetRepository
                .findByUtilisateurIdAndMois(userId, dto.getMois())
                .orElse(new Budget());

        budget.setMontant(dto.getMontant());
        budget.setMois(dto.getMois());
        budget.setUtilisateur(utilisateur);

        Budget saved = budgetRepository.save(budget);
        return ResponseEntity.ok(toDTO(saved));
    }

    private Long extractUserId(String authHeader) {
        return jwtUtil.extractUserId(authHeader.substring(7));
    }

    private BudgetDTO toDTO(Budget budget) {
        BudgetDTO dto = new BudgetDTO();
        dto.setId(budget.getId());
        dto.setMontant(budget.getMontant());
        dto.setMois(budget.getMois());
        return dto;
    }
}
