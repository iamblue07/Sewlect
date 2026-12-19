package com.sewlect.feed.support;

import com.sewlect.feed.enums.FeedSource;
import com.sewlect.feed.properties.FeedMixProperties;
import lombok.AllArgsConstructor;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Component
@AllArgsConstructor
@EnableConfigurationProperties(FeedMixProperties.class)
public class FeedMix {

    private final FeedMixProperties properties;

    public Map<FeedSource, Integer> targets(int batchSize) {
        Map<FeedSource, Integer> shares = new EnumMap<>(FeedSource.class);
        shares.put(FeedSource.FOR_YOU, properties.forYou());
        shares.put(FeedSource.NEW_STYLES, properties.newStyles());
        shares.put(FeedSource.LIKED_BY_OTHERS, properties.likedByOthers());
        int totalShare = shares.values().stream().mapToInt(Integer::intValue).sum();

        Map<FeedSource, Integer> targets = new EnumMap<>(FeedSource.class);
        Map<FeedSource, Integer> remainders = new EnumMap<>(FeedSource.class);
        shares.forEach((source, share) -> {
            targets.put(source, batchSize * share / totalShare);
            remainders.put(source, batchSize * share % totalShare);
        });
        int unassigned = batchSize - targets.values().stream().mapToInt(Integer::intValue).sum();
        List<FeedSource> byRemainder = remainders.keySet().stream()
                .sorted(Comparator.comparing((FeedSource source) -> remainders.get(source)).reversed())
                .toList();
        for (int i = 0; i < unassigned; i++) {
            targets.merge(byRemainder.get(i), 1, Integer::sum);
        }
        return targets;
    }

    public static <T> List<T> interleave(Map<FeedSource, List<T>> groups) {
        int total = groups.values().stream().mapToInt(List::size).sum();
        Map<FeedSource, Integer> credit = new EnumMap<>(FeedSource.class);
        Map<FeedSource, Integer> taken = new EnumMap<>(FeedSource.class);
        List<T> merged = new ArrayList<>(total);
        while (merged.size() < total) {
            FeedSource next = null;
            for (FeedSource source : FeedSource.values()) {
                int size = groups.getOrDefault(source, List.of()).size();
                if (size == 0) {
                    continue;
                }
                int gained = credit.merge(source, size, Integer::sum);
                if (next == null || gained > credit.get(next)) {
                    next = source;
                }
            }
            merged.add(groups.get(next).get(taken.merge(next, 1, Integer::sum) - 1));
            credit.merge(next, -total, Integer::sum);
        }
        return List.copyOf(merged);
    }
}
