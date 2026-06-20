package com.financeapp.repository;

import com.financeapp.entity.Budget;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * Repository JPA pour l'entité Budget.
 */
@Repository
public interface BudgetRepository extends JpaRepository<Budget, Long> {

    // Budget d'un utilisateur pour un mois donné
    Optional<Budget> findByUtilisateurIdAndMois(Long utilisateurId, String mois);

    // Tous les budgets d'un utilisateur
    java.util.List<Budget> findByUtilisateurIdOrderByMoisDesc(Long utilisateurId);
}
