package com.sewlect.common.job.support;

import com.sewlect.catalog.enums.WearProfileMode;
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
    void aModeWithALimit_survivesTheRoundTrip() {
        JobParameters stored = new JobParameters(200, null, null, null, null, null, null, "RULES");

        JobParameters resumed = codec.decodeParameters(codec.encodeParameters(stored));

        assertThat(resumed.mode()).isEqualTo("RULES");
        assertThat(resumed.limit()).isEqualTo(200);
    }

    @Test
    void parametersStoredBeforeTheNewFlags_readAsNotRequested() {
        JobParameters resumed = codec.decodeParameters("{\"limit\":5}");

        assertThat(resumed.dryRunRequested()).isFalse();
        assertThat(resumed.mode()).isNull();
        assertThat(resumed.limit()).isEqualTo(5);
    }

    @Test
    void aWearProfileJobStoredWithTheOldReprofileFlag_stillReadsAndRunsAsTheDefaultMode() {
        JobParameters resumed = codec.decodeParameters("{\"limit\":20,\"reprofile\":true}");

        assertThat(resumed.limit()).isEqualTo(20);
        assertThat(resumed.mode()).isNull();
        assertThat(WearProfileMode.parse(resumed.mode())).contains(WearProfileMode.NEW);
    }
}
