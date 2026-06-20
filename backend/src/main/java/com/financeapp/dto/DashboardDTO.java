package com.financeapp.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * DTO pour le tableau de bord - contient toutes les statistiques.
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class DashboardDTO {

    // Solde actuel = Total revenus - Total dépenses
    private BigDecimal solde;

    // Total de tous les revenus
    private BigDecimal totalRevenus;

    // Total de toutes les dépenses
    private BigDecimal totalDepenses;

    // Budget du mois courant
    private BigDecimal budgetMensuel;

    // Montant restant du budget (budgetMensuel - dépenses du mois)
    private BigDecimal budgetRestant;

    // Indique si le budget est dépassé
    private boolean budgetDepasse;

    // 5 dernières transactions (revenus + dépenses mélangés)
    private List<TransactionRecenteDTO> derniereTransactions;

    // Répartition des dépenses par catégorie (pour graphique)
    private Map<String, BigDecimal> depensesParCategorie;

    // Répartition des revenus par catégorie (pour graphique)
    private Map<String, BigDecimal> revenusParCategorie;

    /**
     * DTO interne représentant une transaction récente dans le dashboard.
     */
    @Data
    @AllArgsConstructor
    @NoArgsConstructor
    public static class TransactionRecenteDTO {
        private Long id;
        private String type;       // "REVENU" ou "DEPENSE"
        private BigDecimal montant;
        private String categorie;
        private String description;
        private String date;
    }
}
