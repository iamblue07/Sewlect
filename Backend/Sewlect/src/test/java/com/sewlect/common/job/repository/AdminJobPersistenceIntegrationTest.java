package com.sewlect.common.job.repository;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import com.sewlect.common.job.service.AdminJobPersistenceService;
import com.sewlect.common.job.support.AdminJobJsonCodec;
import com.sewlect.common.job.support.TestJobHandler;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;
import tools.jackson.databind.json.JsonMapper;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@DataJpaTest
@Import({JpaAuditingConfig.class, AdminJobPersistenceService.class, AdminJobJsonCodec.class,
        AdminJobPersistenceIntegrationTest.Beans.class})
class AdminJobPersistenceIntegrationTest extends AbstractPostgresIntegrationTest {

    @TestConfiguration
    static class Beans {

        @Bean
        Clock clock() {
            return Clock.systemUTC();
        }

        @Bean
        JsonMapper jsonMapper() {
            return JsonMapper.builder().build();
        }
    }

    @Autowired
    private AdminJobPersistenceService persistenceService;

    @Autowired
    private AdminJobRepository adminJobRepository;

    @Autowired
    private AdminJobJsonCodec codec;

    @Autowired
    private EntityManager entityManager;

    private int createdSequence;

    @Test
    void secondActiveJobOfTheSameType_isRejectedByThePartialUniqueIndex() {
        persistenceService.createQueued(handler("EMBED_MISSING", "EMBEDDINGS"), JobParameters.NONE, 10, null);

        assertThatThrownBy(() -> persistenceService.createQueued(handler("EMBED_MISSING", "OTHER"),
                JobParameters.NONE, 10, null))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void secondActiveJobOfTheSameConflictGroup_isRejectedByThePartialUniqueIndex() {
        persistenceService.createQueued(handler("EMBED_MISSING", "EMBEDDINGS"), JobParameters.NONE, 10, null);

        assertThatThrownBy(() -> persistenceService.createQueued(handler("REEMBED_ALL", "EMBEDDINGS"),
                JobParameters.NONE, 10, null))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void finishedJobs_doNotBlockANewStart() {
        AdminJob first = persistenceService.createQueued(handler("EMBED_MISSING", "EMBEDDINGS"), JobParameters.NONE, 10, null);
        persistenceService.finish(first.getId(), AdminJobStatus.ACTIVE, AdminJobStatus.CANCELLED, null);

        AdminJob second = persistenceService.createQueued(handler("EMBED_MISSING", "EMBEDDINGS"), JobParameters.NONE, 10, null);

        assertThat(second.getId()).isNotEqualTo(first.getId());
    }

    @Test
    void typeFilter_returnsOnlyThoseTypesNewestFirstAndCombinesWithStatus() {
        AdminJob embedFailed = finished("EMBED_MISSING", AdminJobStatus.FAILED);
        AdminJob reembedSucceeded = finished("REEMBED_ALL", AdminJobStatus.SUCCEEDED);
        finished("CATALOG_AUDIT", AdminJobStatus.FAILED);
        AdminJob reembedFailed = finished("REEMBED_ALL", AdminJobStatus.FAILED);
        entityManager.clear();
        PageRequest page = PageRequest.of(0, 20);

        assertThat(adminJobRepository.findByTypeInOrderByCreatedAtDescIdDesc(List.of("REEMBED_ALL"), page))
                .extracting(AdminJob::getId)
                .containsExactly(reembedFailed.getId(), reembedSucceeded.getId());
        assertThat(adminJobRepository.findByTypeInOrderByCreatedAtDescIdDesc(
                List.of("EMBED_MISSING", "REEMBED_ALL"), page))
                .extracting(AdminJob::getId)
                .containsExactly(reembedFailed.getId(), reembedSucceeded.getId(), embedFailed.getId());
        assertThat(adminJobRepository.findByStatusAndTypeInOrderByCreatedAtDescIdDesc(AdminJobStatus.FAILED,
                List.of("EMBED_MISSING", "REEMBED_ALL"), page))
                .extracting(AdminJob::getId)
                .containsExactly(reembedFailed.getId(), embedFailed.getId());
    }

    @Test
    void startupRecovery_interruptsRunningAndQueuedJobsAndCancelsCancellingOnes() {
        AdminJob running = runningJob("A");
        AdminJob queued = persistenceService.createQueued(handler("B", "B"), JobParameters.NONE, 10, null);
        AdminJob cancelling = runningJob("C");
        persistenceService.requestCancel(cancelling.getId());

        persistenceService.interruptAll();

        assertThat(status(running)).isEqualTo(AdminJobStatus.INTERRUPTED);
        assertThat(status(queued)).isEqualTo(AdminJobStatus.INTERRUPTED);
        assertThat(status(cancelling)).isEqualTo(AdminJobStatus.CANCELLED);
    }

    @Test
    void staleSweep_interruptsOnlyJobsWithoutRecentProgress() {
        AdminJob stale = runningJob("A");
        AdminJob fresh = runningJob("B");
        entityManager.createNativeQuery("UPDATE admin_jobs SET last_progress_at = :at WHERE id = :id")
                .setParameter("at", LocalDateTime.now(ZoneOffset.UTC).minusMinutes(10))
                .setParameter("id", stale.getId())
                .executeUpdate();

        persistenceService.interruptStale(LocalDateTime.now(ZoneOffset.UTC).minusMinutes(5));

        assertThat(status(stale)).isEqualTo(AdminJobStatus.INTERRUPTED);
        assertThat(status(fresh)).isEqualTo(AdminJobStatus.RUNNING);
    }

    @Test
    void resume_continuesTheProcessedCountAndCountsTheAttempt() {
        AdminJob job = runningJob("A");
        persistenceService.saveProgress(job.getId(), 40, 2, "cursor", List.of(), Map.of("OK", 40L));
        persistenceService.interruptAll();

        assertThat(persistenceService.requeue(job.getId())).isTrue();
        assertThat(persistenceService.markRunning(job.getId())).isTrue();
        entityManager.clear();

        AdminJob resumed = adminJobRepository.findById(job.getId()).orElseThrow();
        assertThat(resumed.getAttempt()).isEqualTo(2);
        assertThat(resumed.getProcessed()).isEqualTo(40);
        assertThat(resumed.getProcessedAtAttemptStart()).isEqualTo(40);
        assertThat(resumed.getFailed()).isZero();
        assertThat(resumed.getCheckpoint()).isEqualTo("cursor");
        assertThat(codec.decodeSummary(resumed.getSummary())).containsEntry("OK", 40L);
    }

    @Test
    void requeue_refusesASucceededJob() {
        AdminJob job = runningJob("A");
        persistenceService.finish(job.getId(), AdminJobStatus.IN_PROGRESS, AdminJobStatus.SUCCEEDED, null);

        assertThat(persistenceService.requeue(job.getId())).isFalse();
    }

    private AdminJob finished(String type, AdminJobStatus status) {
        AdminJob job = persistenceService.createQueued(handler(type, type), JobParameters.NONE, 10, null);
        persistenceService.finish(job.getId(), AdminJobStatus.ACTIVE, status, null);
        entityManager.createNativeQuery("UPDATE admin_jobs SET created_at = :createdAt WHERE id = :id")
                .setParameter("createdAt", LocalDateTime.of(2026, 12, 7, 10, 0).plusMinutes(++createdSequence))
                .setParameter("id", job.getId())
                .executeUpdate();
        return job;
    }

    private AdminJob runningJob(String type) {
        AdminJob job = persistenceService.createQueued(handler(type, type), JobParameters.NONE, 100, null);
        persistenceService.markRunning(job.getId());
        return job;
    }

    private AdminJobStatus status(AdminJob job) {
        entityManager.clear();
        return adminJobRepository.findById(job.getId()).orElseThrow().getStatus();
    }

    private TestJobHandler handler(String type, String group) {
        return new TestJobHandler(type, group, context -> {
        });
    }
}
