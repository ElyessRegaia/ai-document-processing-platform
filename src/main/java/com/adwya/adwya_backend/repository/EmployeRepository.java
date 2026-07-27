package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Employe;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface EmployeRepository
        extends JpaRepository<Employe, Long>, JpaSpecificationExecutor<Employe> {

    Optional<Employe> findByMatricule(String matricule);

    boolean existsByMatricule(String matricule);

    @Query("select distinct e.site from Employe e "
            + "where e.site is not null and e.site <> '' order by e.site")
    List<String> findDistinctSites();

    @Query("select distinct e.service from Employe e "
            + "where e.service is not null and e.service <> '' order by e.service")
    List<String> findDistinctServices();

    @Query("select distinct e.statut from Employe e "
            + "where e.statut is not null and e.statut <> '' order by e.statut")
    List<String> findDistinctStatuts();
}
