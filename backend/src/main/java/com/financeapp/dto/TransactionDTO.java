package com.financeapp.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * DTO générique pour les revenus et dépenses (transactions).
 */
@Data
public class TransactionDTO {

    private Long id;

    @NotNull(message = "Le montant est obligatoire")
    @DecimalMin(value = "0.01", message = "Le montant doit être positif")
    private BigDecimal montant;

    @NotBlank(message = "La catégorie est obligatoire")
    private String categorie;

    private String description;

    @NotNull(message = "La date est obligatoire")
    private LocalDate date;
}
