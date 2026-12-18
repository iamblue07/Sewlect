package com.sewlect.feed.support;

import com.sewlect.feed.dto.FeedCursor;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class FeedCursorCodecTest {

    private final FeedCursorCodec codec = new FeedCursorCodec();

    @Test
    void encodeThenDecode_roundTripsThePosition() {
        assertThat(codec.decode(codec.encode(new FeedCursor(123_456_789L)))).contains(new FeedCursor(123_456_789L));
    }

    @Test
    void encodeThenDecode_roundTripsPositionZeroAndTheLargestPosition() {
        assertThat(codec.decode(codec.encode(new FeedCursor(0)))).contains(new FeedCursor(0));
        assertThat(codec.decode(codec.encode(new FeedCursor(Long.MAX_VALUE)))).contains(new FeedCursor(Long.MAX_VALUE));
    }

    @Test
    void encode_isUrlSafeWithoutPaddingAndCarriesTheVersion() {
        String token = codec.encode(new FeedCursor(42));

        assertThat(token).doesNotContain("=", "+", "/");
        assertThat(new String(Base64.getUrlDecoder().decode(token), StandardCharsets.UTF_8)).isEqualTo("q1:42");
    }

    @Test
    void decode_anOldRankAndIdCursor_isNoCursor() {
        String oldCursor = base64("0.7500:" + UUID.randomUUID());

        assertThat(codec.decode(oldCursor)).isEmpty();
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"   ", "not base64 !!", "%%%"})
    void decode_missingOrUnreadable_isNoCursor(String cursor) {
        assertThat(codec.decode(cursor)).isEmpty();
    }

    @Test
    void decode_rightVersionButNotANumber_isNoCursor() {
        assertThat(codec.decode(base64("q1:abc"))).isEmpty();
        assertThat(codec.decode(base64("q1:"))).isEmpty();
        assertThat(codec.decode(base64("q1:99999999999999999999"))).isEmpty();
    }

    @Test
    void decode_aNegativePosition_isNoCursor() {
        assertThat(codec.decode(base64("q1:-5"))).isEmpty();
    }

    @Test
    void decode_anUnknownVersion_isNoCursor() {
        assertThat(codec.decode(base64("q2:5"))).isEmpty();
    }

    @Test
    void decode_surroundingWhitespace_isIgnored() {
        assertThat(codec.decode("  " + codec.encode(new FeedCursor(7)) + "\n")).contains(new FeedCursor(7));
    }

    private static String base64(String raw) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(raw.getBytes(StandardCharsets.UTF_8));
    }
}
