package com.financeapp.dto.profile;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ProfileResponse {
    private String nom;
    private String email;
    private String dateInscription; // String format for better compatibility
    private BigDecimal totalRevenus;
    private BigDecimal totalDepenses;
    private BigDecimal budgetActuel;
}
