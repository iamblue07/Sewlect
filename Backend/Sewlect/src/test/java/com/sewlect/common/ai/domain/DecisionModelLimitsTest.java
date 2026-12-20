package com.sewlect.common.ai.domain;

import com.sewlect.support.DeepInfraTestProperties;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class DecisionModelLimitsTest {

    @Test
    void drexMaxV2_allows16QuestionsAnd52Options() {
        assertThat(DecisionModelLimits.DREX_MAX_V2).isEqualTo("nace-ai/drex-max-v2");
        assertThat(DeepInfraTestProperties.limits().of("nace-ai/drex-max-v2")).isEqualTo(new DecisionModelLimits(16, 52));
    }

    @Test
    void retiredDrexMax_isNoLongerListed() {
        assertThat(DeepInfraTestProperties.limits().of("nace-ai/drex-max"))
                .isEqualTo(DeepInfraTestProperties.limits().fallback());
    }
}
