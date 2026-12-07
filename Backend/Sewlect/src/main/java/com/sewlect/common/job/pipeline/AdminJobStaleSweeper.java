package com.sewlect.common.job.pipeline;

import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.AdminJobPersistenceService;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.LocalDateTime;

@Slf4j
@Component
@AllArgsConstructor
public class AdminJobStaleSweeper {

    private final AdminJobPersistenceService persistenceService;
    private final AdminJobProperties properties;
    private final Clock clock;

    @Scheduled(fixedRateString = "${common.job.sweep-interval-ms}")
    public void sweepStaleJobs() {
        LocalDateTime cutoff = LocalDateTime.now(clock).minus(properties.staleAfter());
        int swept = persistenceService.interruptStale(cutoff);
        if (swept > 0) {
            log.warn("Marked {} admin job(s) without progress since {} as interrupted or cancelled", swept, cutoff);
        }
    }
}
