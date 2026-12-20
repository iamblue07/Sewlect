package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.VocabularyEntry;
import com.sewlect.common.ai.domain.DecisionModelLimits;
import com.sewlect.support.DeepInfraTestProperties;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AuditOptionSelectorTest {

    private static final int WIDE_OPTIONS = 255;
    private static final int DREX_MAX_V2_OPTIONS = DeepInfraTestProperties.limits().of(DecisionModelLimits.DREX_MAX_V2).maxChoiceOptions();
    private static final int DEFAULT_OPTIONS = DeepInfraTestProperties.limits().fallback().maxChoiceOptions();

    private final AuditOptionSelector selector = new AuditOptionSelector();

    @Test
    void smallVocabulary_offersEveryValue() {
        List<String> options = selector.select(vocabulary(4), "value-2", WIDE_OPTIONS);

        assertThat(options).containsExactly("value-0", "value-1", "value-2", "value-3");
    }

    @Test
    void moreValuesThanTheLimit_offersTheMostFrequentPlusTheCurrentValue() {
        List<String> options = selector.select(vocabulary(300), "value-280", WIDE_OPTIONS);

        assertThat(options).hasSize(255);
        assertThat(options.subList(0, 254)).containsExactlyElementsOf(
                IntStream.range(0, 254).mapToObj(i -> "value-" + i).toList());
        assertThat(options.getLast()).isEqualTo("value-280");
    }

    @Test
    void moreValuesThanTheLimit_currentAmongTheMostFrequent_offersTheMostFrequent() {
        List<String> options = selector.select(vocabulary(300), "value-3", WIDE_OPTIONS);

        assertThat(options).hasSize(255);
        assertThat(options.getLast()).isEqualTo("value-254");
    }

    @Test
    void unknownCurrentValue_offersTheMostFrequentValuesOnly() {
        List<String> options = selector.select(vocabulary(300), null, WIDE_OPTIONS);

        assertThat(options).hasSize(255);
        assertThat(options).doesNotContainNull();
    }

    @Test
    void wideLimit_142ArticleTypes_offersEveryArticleType() {
        List<String> options = selector.select(vocabulary(142), "value-141", WIDE_OPTIONS);

        assertThat(options).hasSize(142).endsWith("value-141");
    }

    @Test
    void drexMaxV2_142ArticleTypes_areCutTo52KeepingTheCurrentValue() {
        List<String> options = selector.select(vocabulary(142), "value-141", DREX_MAX_V2_OPTIONS);

        assertThat(DREX_MAX_V2_OPTIONS).isEqualTo(52);
        assertThat(options).hasSize(52).endsWith("value-141");
    }

    @Test
    void unlistedModel_142ArticleTypes_areCutToTheDefaultLimitKeepingTheCurrentValue() {
        List<String> options = selector.select(vocabulary(142), "value-141", DEFAULT_OPTIONS);

        assertThat(options).hasSize(52).endsWith("value-141");
    }

    @Test
    void aLimitBelowOne_isRejected() {
        assertThatThrownBy(() -> selector.select(vocabulary(3), null, 0))
                .isInstanceOf(IllegalArgumentException.class);
    }

    private List<VocabularyEntry> vocabulary(int size) {
        return IntStream.range(0, size).mapToObj(i -> new VocabularyEntry("value-" + i, 1000L - i)).toList();
    }
}
