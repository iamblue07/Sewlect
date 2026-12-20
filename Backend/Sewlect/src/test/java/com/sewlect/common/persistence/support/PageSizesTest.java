package com.sewlect.common.persistence.support;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import static org.assertj.core.api.Assertions.assertThat;

class PageSizesTest {

    private static final PageLimits LIMITS = new PageLimits(20, 50);

    @ParameterizedTest(name = "size {0} -> {1}")
    @CsvSource({"1, 1", "50, 50", "51, 50", "1000, 50", "0, 20", "-5, 20"})
    void clamp_fallsBackToTheDefaultBelowOne(int requested, int expected) {
        assertThat(PageSizes.clamp(requested, LIMITS)).isEqualTo(expected);
    }

    @ParameterizedTest(name = "size {0} -> {1}")
    @CsvSource({"1, 1", "50, 50", "51, 50", "1000, 50", "0, 1", "-5, 1"})
    void clampToRange_raisesToOneBelowOne(int requested, int expected) {
        assertThat(PageSizes.clampToRange(requested, LIMITS)).isEqualTo(expected);
    }

    @Test
    void noRequestedSize_isTheDefault() {
        assertThat(PageSizes.clamp(null, LIMITS)).isEqualTo(20);
        assertThat(PageSizes.clampToRange(null, LIMITS)).isEqualTo(20);
    }
}
