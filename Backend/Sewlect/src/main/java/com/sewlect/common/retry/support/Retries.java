package com.sewlect.common.retry.support;

import org.springframework.core.retry.RetryException;
import org.springframework.core.retry.RetryPolicy;
import org.springframework.core.retry.RetryTemplate;
import org.springframework.util.backoff.BackOff;

import java.time.Duration;
import java.util.function.BiFunction;
import java.util.function.Predicate;
import java.util.function.Supplier;

public final class Retries {

    private Retries() {
    }

    public static <R> R call(int maxRetries, Predicate<Throwable> retryable,
                             BiFunction<Throwable, Integer, Duration> delayBeforeRetry, Supplier<R> action) {
        try {
            return new RetryTemplate(new FailureAwarePolicy(maxRetries, retryable, delayBeforeRetry))
                    .execute(action::get);
        } catch (RetryException exhausted) {
            if (exhausted.getCause() instanceof RuntimeException failure) {
                throw failure;
            }
            if (exhausted.getCause() instanceof Error error) {
                throw error;
            }
            throw new IllegalStateException(exhausted.getCause());
        }
    }

    private static final class FailureAwarePolicy implements RetryPolicy {

        private final int maxRetries;
        private final Predicate<Throwable> retryable;
        private final BiFunction<Throwable, Integer, Duration> delayBeforeRetry;
        private Throwable lastFailure;
        private int retries;

        private FailureAwarePolicy(int maxRetries, Predicate<Throwable> retryable,
                                   BiFunction<Throwable, Integer, Duration> delayBeforeRetry) {
            this.maxRetries = maxRetries;
            this.retryable = retryable;
            this.delayBeforeRetry = delayBeforeRetry;
        }

        @Override
        public boolean shouldRetry(Throwable failure) {
            lastFailure = failure;
            return retries < maxRetries && retryable.test(failure);
        }

        @Override
        public BackOff getBackOff() {
            return () -> () -> {
                Duration delay = delayBeforeRetry.apply(lastFailure, retries++);
                return Math.max(0, delay.toMillis());
            };
        }
    }
}
