package com.financeapp.repository;

import com.financeapp.entity.Depense;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;

/**
 * Repository JPA pour l'entité Depense.
 */
@Repository
public interface DepenseRepository extends JpaRepository<Depense, Long> {

    // Toutes les dépenses d'un utilisateur, triées par date décroissante
    List<Depense> findByUtilisateurIdOrderByDateDesc(Long utilisateurId);

    // Somme totale des dépenses d'un utilisateur
    @Query("SELECT COALESCE(SUM(d.montant), 0) FROM Depense d WHERE d.utilisateur.id = :userId")
    BigDecimal sumMontantByUtilisateurId(@Param("userId") Long userId);

    // Dépenses par catégorie pour le graphique camembert
    @Query("SELECT d.categorie, SUM(d.montant) FROM Depense d WHERE d.utilisateur.id = :userId GROUP BY d.categorie")
    List<Object[]> sumByCategorie(@Param("userId") Long userId);

    // Dépenses d'un mois donné (format YYYY-MM)
    @Query("SELECT d FROM Depense d WHERE d.utilisateur.id = :userId AND FUNCTION('DATE_FORMAT', d.date, '%Y-%m') = :mois")
    List<Depense> findByUtilisateurIdAndMois(@Param("userId") Long userId, @Param("mois") String mois);

    // Dépenses du mois courant pour comparaison avec le budget
    @Query("SELECT COALESCE(SUM(d.montant), 0) FROM Depense d WHERE d.utilisateur.id = :userId AND FUNCTION('DATE_FORMAT', d.date, '%Y-%m') = :mois")
    BigDecimal sumDepensesParMois(@Param("userId") Long userId, @Param("mois") String mois);
}
