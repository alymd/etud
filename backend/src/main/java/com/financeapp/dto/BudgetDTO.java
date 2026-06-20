package com.financeapp.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;

/**
 * DTO pour la gestion du budget mensuel.
 */
@Data
public class BudgetDTO {

    private Long id;

    @NotNull(message = "Le montant du budget est obligatoire")
    @DecimalMin(value = "0.01", message = "Le montant doit être positif")
    private BigDecimal montant;

    /**
     * Mois au format "YYYY-MM" ex: "2024-01"
     */
    @NotBlank(message = "Le mois est obligatoire (format: YYYY-MM)")
    private String mois;
}
