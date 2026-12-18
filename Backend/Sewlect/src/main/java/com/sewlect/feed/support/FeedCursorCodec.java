package com.sewlect.feed.support;

import com.sewlect.feed.dto.FeedCursor;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.Optional;

@Component
public class FeedCursorCodec {

    static final String VERSION_PREFIX = "q1:";

    public String encode(FeedCursor cursor) {
        String raw = VERSION_PREFIX + cursor.position();
        return Base64.getUrlEncoder().withoutPadding().encodeToString(raw.getBytes(StandardCharsets.UTF_8));
    }

    public Optional<FeedCursor> decode(@Nullable String cursor) {
        if (cursor == null || cursor.isBlank()) {
            return Optional.empty();
        }
        try {
            String raw = new String(Base64.getUrlDecoder().decode(cursor.strip()), StandardCharsets.UTF_8);
            if (!raw.startsWith(VERSION_PREFIX)) {
                return Optional.empty();
            }
            long position = Long.parseLong(raw.substring(VERSION_PREFIX.length()));
            return position < 0 ? Optional.empty() : Optional.of(new FeedCursor(position));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }
}
