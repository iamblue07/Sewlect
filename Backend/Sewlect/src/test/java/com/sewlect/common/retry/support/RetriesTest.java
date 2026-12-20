package com.sewlect.common.retry.support;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class RetriesTest {

    @Test
    void call_retriesUpToTheLimitAsksForEachDelayAndRethrowsTheLastFailure() {
        AtomicInteger attempts = new AtomicInteger();
        List<Integer> retries = new ArrayList<>();

        assertThatThrownBy(() -> Retries.call(2, IllegalStateException.class::isInstance,
                (failure, retry) -> {
                    retries.add(retry);
                    return Duration.ZERO;
                },
                () -> {
                    throw new IllegalStateException("attempt " + attempts.incrementAndGet());
                })).isInstanceOf(IllegalStateException.class).hasMessage("attempt 3");

        assertThat(attempts).hasValue(3);
        assertThat(retries).containsExactly(0, 1);
    }

    @Test
    void call_waitsForTheDelayBeforeRetrying() {
        AtomicInteger attempts = new AtomicInteger();
        long startedAt = System.nanoTime();

        String result = Retries.call(1, failure -> true, (failure, retry) -> Duration.ofMillis(100), () -> {
            if (attempts.incrementAndGet() == 1) {
                throw new IllegalStateException();
            }
            return "done";
        });

        assertThat(result).isEqualTo("done");
        assertThat(Duration.ofNanos(System.nanoTime() - startedAt)).isGreaterThanOrEqualTo(Duration.ofMillis(100));
    }

    @Test
    void call_doesNotRetryAFailureThatIsNotRetryable() {
        AtomicInteger attempts = new AtomicInteger();

        assertThatThrownBy(() -> Retries.call(3, failure -> false, (failure, retry) -> Duration.ZERO, () -> {
            attempts.incrementAndGet();
            throw new IllegalArgumentException("no");
        })).isInstanceOf(IllegalArgumentException.class).hasMessage("no");

        assertThat(attempts).hasValue(1);
    }
}
