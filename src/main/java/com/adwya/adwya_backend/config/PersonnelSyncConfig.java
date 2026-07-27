package com.adwya.adwya_backend.config;

import com.adwya.adwya_backend.repository.EmployeRepository;
import com.adwya.adwya_backend.service.EmployeService;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class PersonnelSyncConfig implements ApplicationRunner {

    private static final Logger log =
            LoggerFactory.getLogger(PersonnelSyncConfig.class);

    private final EmployeRepository employeRepository;
    private final EmployeService employeService;

    @Value("${adwya.personnel.sync-on-startup}")
    private boolean syncOnStartup;

    @Override
    public void run(ApplicationArguments args) {
        if (!syncOnStartup || employeRepository.count() > 0) {
            return;
        }

        try {
            var result = employeService.synchronizeFromExcel();
            log.info(
                    "Référentiel personnel synchronisé : {} employé(s)",
                    result.databaseCount()
            );
        } catch (RuntimeException error) {
            log.warn(
                    "Synchronisation initiale du personnel impossible. "
                            + "Elle pourra être relancée depuis l'interface.",
                    error
            );
        }
    }
}
