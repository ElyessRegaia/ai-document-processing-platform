package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.EmployeFacetsDto;
import com.adwya.adwya_backend.dto.EmployeRequestDto;
import com.adwya.adwya_backend.dto.EmployeResponseDto;
import com.adwya.adwya_backend.dto.EmployeSourceDto;
import com.adwya.adwya_backend.dto.EmployeSyncResultDto;
import com.adwya.adwya_backend.dto.PersonnelSourceResponseDto;
import com.adwya.adwya_backend.entity.Employe;
import com.adwya.adwya_backend.entity.Dossier;
import com.adwya.adwya_backend.exception.AiServiceException;
import com.adwya.adwya_backend.exception.EmployeMatriculeExistsException;
import com.adwya.adwya_backend.exception.EmployeNotFoundException;
import com.adwya.adwya_backend.repository.EmployeRepository;
import com.adwya.adwya_backend.repository.EmployeSpecifications;
import com.adwya.adwya_backend.repository.DossierRepository;
import com.adwya.adwya_backend.service.EmployeService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class EmployeServiceImpl implements EmployeService {

    private final EmployeRepository employeRepository;
    private final DossierRepository dossierRepository;
    private final RestClient aiServiceRestClient;

    public EmployeServiceImpl(
            EmployeRepository employeRepository,
            DossierRepository dossierRepository,
            @Qualifier("aiServiceRestClient") RestClient aiServiceRestClient) {
        this.employeRepository = employeRepository;
        this.dossierRepository = dossierRepository;
        this.aiServiceRestClient = aiServiceRestClient;
    }

    @Override
    @Transactional(readOnly = true)
    public Page<EmployeResponseDto> getAll(
            String search,
            String site,
            String service,
            String statut,
            Pageable pageable) {
        return employeRepository
                .findAll(
                        EmployeSpecifications.search(
                                search,
                                site,
                                service,
                                statut
                        ),
                        pageable
                )
                .map(this::toResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public EmployeFacetsDto getFacets() {
        return new EmployeFacetsDto(
                employeRepository.findDistinctSites(),
                employeRepository.findDistinctServices(),
                employeRepository.findDistinctStatuts()
        );
    }

    @Override
    @Transactional
    public EmployeResponseDto create(EmployeRequestDto request) {
        String matricule = request.getMatricule().trim();

        if (employeRepository.existsByMatricule(matricule)) {
            throw new EmployeMatriculeExistsException(matricule);
        }

        Employe employee = new Employe();
        employee.setMatricule(matricule);
        employee.setSource("MANUAL");
        applyRequest(employee, request);

        employee = employeRepository.save(employee);
        synchronizeDossier(employee, null);
        return toResponse(employee);
    }

    @Override
    @Transactional
    public EmployeResponseDto update(Long id, EmployeRequestDto request) {
        Employe employee = findOrThrow(id);
        String previousMatricule = employee.getMatricule();
        String matricule = request.getMatricule().trim();

        if (!employee.getMatricule().equals(matricule)
                && employeRepository.existsByMatricule(matricule)) {
            throw new EmployeMatriculeExistsException(matricule);
        }

        employee.setMatricule(matricule);
        applyRequest(employee, request);

        employee = employeRepository.save(employee);
        synchronizeDossier(employee, previousMatricule);
        return toResponse(employee);
    }

    @Override
    @Transactional
    public EmployeResponseDto changeStatut(Long id, String statut) {
        Employe employee = findOrThrow(id);
        employee.setStatut(statut);
        employee.setDateSynchronisation(LocalDateTime.now());
        employee = employeRepository.save(employee);
        synchronizeDossier(employee, null);
        return toResponse(employee);
    }

    @Override
    @Transactional
    public void delete(Long id) {
        Employe employee = findOrThrow(id);
        dossierRepository.findByMatricule(employee.getMatricule())
                .ifPresent(dossier -> {
                    dossier.setStatut("INACTIF");
                    dossierRepository.save(dossier);
                });
        employeRepository.delete(employee);
    }

    @Override
    @Transactional
    public EmployeSyncResultDto synchronizeFromExcel() {
        PersonnelSourceResponseDto source = fetchPersonnelSource();
        List<EmployeSourceDto> sourceEmployees = source.getEmployees();
        LocalDateTime synchronizedAt = LocalDateTime.now();

        Map<String, Employe> existingByMatricule = new HashMap<>();
        employeRepository.findAll().forEach(employee ->
                existingByMatricule.put(employee.getMatricule(), employee)
        );

        int inserted = 0;
        int updated = 0;
        int skipped = 0;

        for (EmployeSourceDto sourceEmployee : sourceEmployees) {
            if (!StringUtils.hasText(sourceEmployee.getMatricule())
                    || !StringUtils.hasText(sourceEmployee.getNom())) {
                skipped++;
                continue;
            }

            Employe employee = existingByMatricule.get(
                    sourceEmployee.getMatricule()
            );

            if (employee == null) {
                employee = new Employe();
                employee.setMatricule(sourceEmployee.getMatricule());
                existingByMatricule.put(employee.getMatricule(), employee);
                inserted++;
            } else {
                updated++;
            }

            applySource(employee, sourceEmployee, synchronizedAt);
            employeRepository.save(employee);
        }

        employeRepository.flush();

        return new EmployeSyncResultDto(
                source.getCount(),
                inserted,
                updated,
                skipped,
                employeRepository.count(),
                synchronizedAt
        );
    }

    private PersonnelSourceResponseDto fetchPersonnelSource() {
        try {
            PersonnelSourceResponseDto response = aiServiceRestClient
                    .get()
                    .uri("/api/employees")
                    .retrieve()
                    .body(PersonnelSourceResponseDto.class);

            if (response == null || response.getEmployees() == null) {
                throw new AiServiceException(
                        "Le service Python a renvoyé un référentiel vide"
                );
            }

            return response;
        } catch (RestClientException error) {
            throw new AiServiceException(
                    "Impossible de synchroniser le fichier personnel depuis FastAPI",
                    error
            );
        }
    }

    private void applySource(
            Employe employee,
            EmployeSourceDto source,
            LocalDateTime synchronizedAt) {
        employee.setNom(source.getNom());
        employee.setPrenom(source.getPrenom());
        employee.setFonction(source.getFonction());
        employee.setSite(source.getSite());
        employee.setService(source.getService());
        employee.setDateRecrutement(source.getDateRecrutement());
        employee.setSignataire(source.getSignataire());
        employee.setEmail(source.getEmail());
        employee.setSoldeConge(source.getSoldeConge());
        employee.setDernierMajSoldeConge(source.getDernierMajSoldeConge());
        employee.setEtat(source.getEtat());
        employee.setStatut(source.getStatut());
        employee.setSociete(source.getSociete());
        employee.setSource("EXCEL");
        employee.setDateSynchronisation(synchronizedAt);
    }

    private void applyRequest(Employe employee, EmployeRequestDto request) {
        employee.setNom(request.getNom().trim());
        employee.setPrenom(optionalText(request.getPrenom()));
        employee.setFonction(optionalText(request.getFonction()));
        employee.setSite(optionalText(request.getSite()));
        employee.setService(optionalText(request.getService()));
        employee.setDateRecrutement(request.getDateRecrutement());
        employee.setSignataire(optionalText(request.getSignataire()));
        employee.setEmail(optionalText(request.getEmail()));
        employee.setSoldeConge(request.getSoldeConge());
        employee.setDernierMajSoldeConge(
                request.getDernierMajSoldeConge()
        );
        employee.setEtat(optionalText(request.getEtat()));
        employee.setStatut(
                StringUtils.hasText(request.getStatut())
                        ? request.getStatut()
                        : "Actif"
        );
        employee.setSociete(optionalText(request.getSociete()));
        employee.setDateSynchronisation(LocalDateTime.now());
    }

    private String optionalText(String value) {
        return StringUtils.hasText(value) ? value.trim() : null;
    }

    private void synchronizeDossier(
            Employe employee,
            String previousMatricule) {
        Dossier dossier = null;

        if (StringUtils.hasText(previousMatricule)) {
            dossier = dossierRepository
                    .findByMatricule(previousMatricule)
                    .orElse(null);
        }

        if (dossier == null) {
            dossier = dossierRepository
                    .findByMatricule(employee.getMatricule())
                    .orElseGet(Dossier::new);
        }

        dossier.setMatricule(employee.getMatricule());
        dossier.setNomEmploye(employee.getNom());
        dossier.setPrenomEmploye(
                employee.getPrenom() == null ? "" : employee.getPrenom()
        );
        dossier.setDepartement(employee.getService());
        dossier.setPoste(employee.getFonction());
        dossier.setDateEmbauche(employee.getDateRecrutement());
        dossier.setStatut(
                "Actif".equalsIgnoreCase(employee.getStatut())
                        ? "ACTIF"
                        : "INACTIF"
        );
        if (dossier.getDateCreation() == null) {
            dossier.setDateCreation(LocalDateTime.now());
        }
        dossierRepository.save(dossier);
    }

    private Employe findOrThrow(Long id) {
        return employeRepository.findById(id)
                .orElseThrow(() -> new EmployeNotFoundException(id));
    }

    private EmployeResponseDto toResponse(Employe employee) {
        return new EmployeResponseDto(
                employee.getId(),
                employee.getMatricule(),
                employee.getNom(),
                employee.getPrenom(),
                employee.getFonction(),
                employee.getSite(),
                employee.getService(),
                employee.getDateRecrutement(),
                employee.getSignataire(),
                employee.getEmail(),
                employee.getSoldeConge(),
                employee.getDernierMajSoldeConge(),
                employee.getEtat(),
                employee.getStatut(),
                employee.getSociete(),
                employee.getDateSynchronisation()
        );
    }
}
