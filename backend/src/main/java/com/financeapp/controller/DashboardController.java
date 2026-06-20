package com.financeapp.controller;

import com.financeapp.config.JwtUtil;
import com.financeapp.dto.DashboardDTO;
import com.financeapp.entity.Depense;
import com.financeapp.entity.Revenu;
import com.financeapp.repository.BudgetRepository;
import com.financeapp.repository.DepenseRepository;
import com.financeapp.repository.RevenuRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Contrôleur REST pour le tableau de bord.
 * GET /api/dashboard - Retourne toutes les statistiques de l'utilisateur.
 */
@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class DashboardController {

    @Autowired
    private RevenuRepository revenuRepository;

    @Autowired
    private DepenseRepository depenseRepository;

    @Autowired
    private BudgetRepository budgetRepository;

    @Autowired
    private JwtUtil jwtUtil;

    /**
     * GET /api/dashboard
     * Retourne: solde, totaux, budget, dernières transactions, statistiques par catégorie.
     */
    @GetMapping("/dashboard")
    public ResponseEntity<DashboardDTO> getDashboard(
            @RequestHeader("Authorization") String authHeader) {

        Long userId = extractUserIdFromToken(authHeader);

        // Mois courant au format YYYY-MM
        String moisCourant = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM"));

        // Calcul des totaux
        BigDecimal totalRevenus = revenuRepository.sumMontantByUtilisateurId(userId);
        BigDecimal totalDepenses = depenseRepository.sumMontantByUtilisateurId(userId);
        BigDecimal solde = totalRevenus.subtract(totalDepenses);

        // Budget du mois courant
        BigDecimal budgetMensuel = budgetRepository
                .findByUtilisateurIdAndMois(userId, moisCourant)
                .map(b -> b.getMontant())
                .orElse(BigDecimal.ZERO);

        // Dépenses du mois pour comparaison budget
        BigDecimal depensesMois = depenseRepository.sumDepensesParMois(userId, moisCourant);
        BigDecimal budgetRestant = budgetMensuel.subtract(depensesMois);
        boolean budgetDepasse = budgetMensuel.compareTo(BigDecimal.ZERO) > 0
                && depensesMois.compareTo(budgetMensuel) > 0;

        // Dernières transactions (5 revenus + 5 dépenses, triés par date)
        List<DashboardDTO.TransactionRecenteDTO> transactions = new ArrayList<>();

        revenuRepository.findByUtilisateurIdOrderByDateDesc(userId)
                .stream().limit(5)
                .forEach(r -> transactions.add(new DashboardDTO.TransactionRecenteDTO(
                        r.getId(), "REVENU", r.getMontant(),
                        r.getCategorie(), r.getDescription(),
                        r.getDate().toString())));

        depenseRepository.findByUtilisateurIdOrderByDateDesc(userId)
                .stream().limit(5)
                .forEach(d -> transactions.add(new DashboardDTO.TransactionRecenteDTO(
                        d.getId(), "DEPENSE", d.getMontant(),
                        d.getCategorie(), d.getDescription(),
                        d.getDate().toString())));

        // Trier par date décroissante et limiter à 10
        transactions.sort((a, b) -> b.getDate().compareTo(a.getDate()));
        List<DashboardDTO.TransactionRecenteDTO> dernieres =
                transactions.stream().limit(10).collect(Collectors.toList());

        // Dépenses par catégorie (pour graphique camembert)
        Map<String, BigDecimal> depensesParCategorie = new LinkedHashMap<>();
        depenseRepository.sumByCategorie(userId)
                .forEach(row -> depensesParCategorie.put(
                        (String) row[0], (BigDecimal) row[1]));

        // Revenus par catégorie
        Map<String, BigDecimal> revenusParCategorie = new LinkedHashMap<>();
        revenuRepository.sumByCategorie(userId)
                .forEach(row -> revenusParCategorie.put(
                        (String) row[0], (BigDecimal) row[1]));

        DashboardDTO dashboard = new DashboardDTO(
                solde, totalRevenus, totalDepenses,
                budgetMensuel, budgetRestant, budgetDepasse,
                dernieres, depensesParCategorie, revenusParCategorie);

        return ResponseEntity.ok(dashboard);
    }

    private Long extractUserIdFromToken(String authHeader) {
        String token = authHeader.substring(7);
        return jwtUtil.extractUserId(token);
    }
}
