package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.dto.AdminJobResponse;
import com.sewlect.common.job.entity.AdminJob;
import com.sewlect.common.job.enums.AdminJobStatus;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

class AdminJobResponseAssemblerTest {

    private static final LocalDateTime STARTED = LocalDateTime.of(2026, 12, 6, 10, 0);

    private final AdminJobJsonCodec codec = new AdminJobJsonCodec(JsonMapper.builder().build());
    private final AdminJobResponseAssembler assembler = new AdminJobResponseAssembler(codec);

    @Test
    void runningJob_rateCountsOnlyThisAttemptAndTheEtaProjectsTheRemainder() {
        AdminJob job = job(AdminJobStatus.RUNNING, 1000, 400, 100, 0, STARTED.plusMinutes(10));

        AdminJobResponse response = assembler.toResponse(job);

        assertThat(response.itemsPerMinute()).isCloseTo(30.0, within(0.001));
        assertThat(response.estimatedFinishAt()).isEqualTo(Instant.parse("2026-12-06T10:30:00Z"));
    }

    @Test
    void failedItemsCountTowardsTheRate() {
        AdminJob job = job(AdminJobStatus.RUNNING, 100, 10, 0, 10, STARTED.plusMinutes(2));

        AdminJobResponse response = assembler.toResponse(job);

        assertThat(response.itemsPerMinute()).isCloseTo(10.0, within(0.001));
    }

    @Test
    void finishedJob_hasARateButNoEta() {
        AdminJob job = job(AdminJobStatus.SUCCEEDED, 100, 100, 0, 0, STARTED.plusMinutes(5));

        AdminJobResponse response = assembler.toResponse(job);

        assertThat(response.itemsPerMinute()).isCloseTo(20.0, within(0.001));
        assertThat(response.estimatedFinishAt()).isNull();
    }

    @Test
    void jobWithoutProgress_hasNeitherRateNorEta() {
        AdminJob job = job(AdminJobStatus.RUNNING, 100, 0, 0, 0, STARTED);

        AdminJobResponse response = assembler.toResponse(job);

        assertThat(response.itemsPerMinute()).isNull();
        assertThat(response.estimatedFinishAt()).isNull();
    }

    private AdminJob job(AdminJobStatus status, long total, long processed, long processedAtAttemptStart, long failed,
                         LocalDateTime lastProgressAt) {
        return AdminJob.builder()
                .id(UUID.randomUUID())
                .type("TEST_JOB")
                .conflictGroup("TEST_JOB")
                .status(status)
                .parameters(codec.encodeParameters(JobParameters.NONE))
                .total(total)
                .processed(processed)
                .processedAtAttemptStart(processedAtAttemptStart)
                .failed(failed)
                .attempt(1)
                .recentErrors(codec.encodeErrors(List.of()))
                .summary(codec.encodeSummary(Map.of()))
                .createdAt(STARTED.minusMinutes(1))
                .startedAt(STARTED)
                .lastProgressAt(lastProgressAt)
                .build();
    }
}
