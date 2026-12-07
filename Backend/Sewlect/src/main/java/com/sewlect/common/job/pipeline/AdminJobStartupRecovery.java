package com.sewlect.common.job.pipeline;

import com.sewlect.common.job.service.AdminJobPersistenceService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@AllArgsConstructor
public class AdminJobStartupRecovery {

    private final AdminJobPersistenceService persistenceService;

    @EventListener(ApplicationReadyEvent.class)
    public void interruptOrphanedJobs() {
        int recovered = persistenceService.interruptAll();
        if (recovered > 0) {
            log.warn("Marked {} admin job(s) left active by the previous run as interrupted or cancelled", recovered);
        }
    }
}
