package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.VocabularyEntry;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;

class AuditOptionSelectorTest {

    private final AuditOptionSelector selector = new AuditOptionSelector();

    @Test
    void smallVocabulary_offersEveryValue() {
        List<String> options = selector.select(vocabulary(4), "value-2");

        assertThat(options).containsExactly("value-0", "value-1", "value-2", "value-3");
    }

    @Test
    void moreThan255Values_offersThe254MostFrequentPlusTheCurrentValue() {
        List<String> options = selector.select(vocabulary(300), "value-280");

        assertThat(options).hasSize(AuditOptionSelector.MAX_OPTIONS);
        assertThat(options.subList(0, 254)).containsExactlyElementsOf(
                IntStream.range(0, 254).mapToObj(i -> "value-" + i).toList());
        assertThat(options.getLast()).isEqualTo("value-280");
    }

    @Test
    void moreThan255Values_currentAmongTheMostFrequent_offersThe255MostFrequent() {
        List<String> options = selector.select(vocabulary(300), "value-3");

        assertThat(options).hasSize(AuditOptionSelector.MAX_OPTIONS);
        assertThat(options.getLast()).isEqualTo("value-254");
    }

    @Test
    void unknownCurrentValue_offersTheMostFrequentValuesOnly() {
        List<String> options = selector.select(vocabulary(300), null);

        assertThat(options).hasSize(AuditOptionSelector.MAX_OPTIONS);
        assertThat(options).doesNotContainNull();
    }

    private List<VocabularyEntry> vocabulary(int size) {
        return IntStream.range(0, size).mapToObj(i -> new VocabularyEntry("value-" + i, 1000L - i)).toList();
    }
}
