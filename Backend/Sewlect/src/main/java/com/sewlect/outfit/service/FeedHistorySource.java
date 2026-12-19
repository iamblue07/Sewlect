package com.sewlect.outfit.service;

import java.util.List;
import java.util.Set;
import java.util.UUID;

public interface FeedHistorySource {

    List<Set<UUID>> recentItemSets(UUID userId, int limit);
}
