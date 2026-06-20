package com.financeapp.dto.profile;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class DeleteAccountRequest {
    @NotBlank(message = "Le mot de passe est obligatoire pour supprimer le compte")
    private String motDePasse;
}
