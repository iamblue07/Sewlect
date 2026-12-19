package com.sewlect.feed.support;

import java.util.UUID;

public interface FeedRefillGuard {

    boolean tryClaim(UUID userId);

    void release(UUID userId);

    boolean isClaimed(UUID userId);

    void markStale(UUID userId);

    boolean takeStale(UUID userId);
}
