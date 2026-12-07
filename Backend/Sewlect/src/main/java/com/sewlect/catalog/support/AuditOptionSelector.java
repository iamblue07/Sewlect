package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.VocabularyEntry;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Component
public class AuditOptionSelector {

    public static final int MAX_OPTIONS = 255;

    public List<String> select(List<VocabularyEntry> vocabulary, @Nullable String current) {
        List<String> options = vocabulary.stream()
                .map(VocabularyEntry::value)
                .limit(MAX_OPTIONS)
                .collect(Collectors.toCollection(ArrayList::new));
        if (current != null && !options.contains(current)) {
            if (options.size() == MAX_OPTIONS) {
                options.removeLast();
            }
            options.add(current);
        }
        return List.copyOf(options);
    }
}
