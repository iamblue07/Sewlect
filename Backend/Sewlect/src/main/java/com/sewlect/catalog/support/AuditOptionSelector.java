package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.VocabularyEntry;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Component
public class AuditOptionSelector {

    public List<String> select(List<VocabularyEntry> vocabulary, @Nullable String current, int maxOptions) {
        if (maxOptions < 1) {
            throw new IllegalArgumentException("maxOptions must be at least 1");
        }
        List<String> options = vocabulary.stream()
                .map(VocabularyEntry::value)
                .limit(maxOptions)
                .collect(Collectors.toCollection(ArrayList::new));
        if (current != null && !options.contains(current)) {
            if (options.size() == maxOptions) {
                options.removeLast();
            }
            options.add(current);
        }
        return List.copyOf(options);
    }
}
