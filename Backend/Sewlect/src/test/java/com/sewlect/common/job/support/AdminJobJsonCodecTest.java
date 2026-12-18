package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobParameters;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import static org.assertj.core.api.Assertions.assertThat;

class AdminJobJsonCodecTest {

    private final AdminJobJsonCodec codec = new AdminJobJsonCodec(JsonMapper.builder().build());

    @Test
    void aDryRun_staysADryRunWhenTheJobIsResumed() {
        JobParameters stored = new JobParameters(null, null, null, null, null, null, true, null);

        JobParameters resumed = codec.decodeParameters(codec.encodeParameters(stored));

        assertThat(resumed.dryRunRequested()).isTrue();
        assertThat(resumed).isEqualTo(stored);
    }

    @Test
    void aReprofileWithALimit_survivesTheRoundTrip() {
        JobParameters stored = new JobParameters(200, null, null, null, null, null, null, true);

        JobParameters resumed = codec.decodeParameters(codec.encodeParameters(stored));

        assertThat(resumed.reprofileRequested()).isTrue();
        assertThat(resumed.limit()).isEqualTo(200);
    }

    @Test
    void parametersStoredBeforeTheNewFlags_readAsNotRequested() {
        JobParameters resumed = codec.decodeParameters("{\"limit\":5}");

        assertThat(resumed.dryRunRequested()).isFalse();
        assertThat(resumed.reprofileRequested()).isFalse();
        assertThat(resumed.limit()).isEqualTo(5);
    }
}
