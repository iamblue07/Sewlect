package com.sewlect.common.job.support;

import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.JobContext;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.function.BiConsumer;
import java.util.function.Consumer;
import java.util.function.Function;

@Component
@AllArgsConstructor
public class ChunkedJobRunner {

    private final AdminJobProperties properties;

    public void runOnce(JobContext context, Runnable step) {
        if (context.remaining() == 0) {
            return;
        }
        context.runLongStep(step);
        context.reportProgress(1, 0);
    }

    public <T> void forEachItem(JobContext context, List<T> items, Function<T, String> subjectId,
                                Consumer<T> step, BiConsumer<T, Throwable> onFailure) {
        long processed = 0;
        long failed = 0;
        for (T item : items) {
            if (context.remaining() - processed <= 0 || context.cancelRequested()) {
                break;
            }
            try {
                step.accept(item);
                processed++;
            } catch (RuntimeException exception) {
                recordFailure(context, item, subjectId, exception, onFailure);
                failed++;
            }
            if (processed + failed >= properties.progressEvery()) {
                context.reportProgress(processed, failed);
                processed = 0;
                failed = 0;
            }
        }
        context.reportProgress(processed, failed);
    }

    public <T> void forEachChunk(JobContext context, ChunkPlan<T> plan, Function<List<T>, ChunkResult> step) {
        UUID cursor = plan.startAfter();
        while ((!plan.limitedToRemaining() || context.remaining() > 0) && !context.cancelRequested()) {
            int size = plan.limitedToRemaining()
                    ? (int) Math.min(plan.chunkSize(), context.remaining())
                    : plan.chunkSize();
            List<T> chunk = plan.nextChunk().apply(cursor, size);
            if (chunk.isEmpty()) {
                return;
            }
            ChunkResult result = step.apply(chunk);
            cursor = plan.idOf().apply(chunk.getLast());
            if (plan.checkpoint() != null) {
                context.saveCheckpoint(plan.checkpoint().apply(cursor));
            }
            context.reportProgress(result.succeeded(), result.failed());
        }
    }

    public <T> ChunkResult eachItem(JobContext context, List<T> chunk, Function<T, String> subjectId,
                                    Consumer<T> step, BiConsumer<T, Throwable> onFailure) {
        long succeeded = 0;
        long failed = 0;
        for (T item : chunk) {
            try {
                step.accept(item);
                succeeded++;
            } catch (RuntimeException exception) {
                recordFailure(context, item, subjectId, exception, onFailure);
                failed++;
            }
        }
        return new ChunkResult(succeeded, failed);
    }

    public <T, R> ChunkResult eachItemInParallel(JobContext context, ExecutorService pool, List<T> chunk,
                                                 Function<T, R> work, BiConsumer<T, R> store,
                                                 Function<T, String> subjectId, BiConsumer<T, Throwable> onFailure,
                                                 String interruptedMessage) {
        List<Future<R>> futures = new ArrayList<>(chunk.size());
        for (T item : chunk) {
            futures.add(pool.submit(() -> work.apply(item)));
        }
        long succeeded = 0;
        long failed = 0;
        for (int index = 0; index < chunk.size(); index++) {
            T item = chunk.get(index);
            try {
                store.accept(item, futures.get(index).get());
                succeeded++;
            } catch (InterruptedException exception) {
                Thread.currentThread().interrupt();
                cancelFrom(futures, index);
                throw new IllegalStateException(interruptedMessage, exception);
            } catch (ExecutionException | RuntimeException exception) {
                Throwable cause = exception instanceof ExecutionException && exception.getCause() != null
                        ? exception.getCause()
                        : exception;
                if (cause instanceof ProviderAccountException refusal) {
                    cancelFrom(futures, index + 1);
                    context.reportProgress(succeeded, failed);
                    throw refusal;
                }
                recordFailure(context, item, subjectId, cause, onFailure);
                failed++;
            }
        }
        return new ChunkResult(succeeded, failed);
    }

    private <T> void recordFailure(JobContext context, T item, Function<T, String> subjectId, Throwable failure,
                                   BiConsumer<T, Throwable> onFailure) {
        onFailure.accept(item, failure);
        context.recordItemError(subjectId.apply(item), String.valueOf(failure.getMessage()));
    }

    private static <R> void cancelFrom(List<Future<R>> futures, int fromIndex) {
        futures.subList(fromIndex, futures.size()).forEach(future -> future.cancel(true));
    }
}
