package com.financeapp.repository;

import com.financeapp.entity.Revenu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;

/**
 * Repository JPA pour l'entité Revenu.
 */
@Repository
public interface RevenuRepository extends JpaRepository<Revenu, Long> {

    // Tous les revenus d'un utilisateur, triés par date décroissante
    List<Revenu> findByUtilisateurIdOrderByDateDesc(Long utilisateurId);

    // Somme totale des revenus d'un utilisateur
    @Query("SELECT COALESCE(SUM(r.montant), 0) FROM Revenu r WHERE r.utilisateur.id = :userId")
    BigDecimal sumMontantByUtilisateurId(@Param("userId") Long userId);

    // Revenus par catégorie pour les statistiques
    @Query("SELECT r.categorie, SUM(r.montant) FROM Revenu r WHERE r.utilisateur.id = :userId GROUP BY r.categorie")
    List<Object[]> sumByCategorie(@Param("userId") Long userId);

    // Revenus d'un mois donné (format YYYY-MM)
    @Query("SELECT r FROM Revenu r WHERE r.utilisateur.id = :userId AND FUNCTION('DATE_FORMAT', r.date, '%Y-%m') = :mois")
    List<Revenu> findByUtilisateurIdAndMois(@Param("userId") Long userId, @Param("mois") String mois);
}
