package com.sewlect.common.job.support;

import com.sewlect.common.exception.ProviderAccountException;
import com.sewlect.common.job.domain.ChunkPlan;
import com.sewlect.common.job.domain.ChunkResult;
import com.sewlect.common.job.properties.AdminJobProperties;
import com.sewlect.common.job.service.JobContext;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.function.Function;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ChunkedJobRunnerTest {

    @Mock
    private JobContext context;

    private final ChunkedJobRunner runner = new ChunkedJobRunner(
            new AdminJobProperties(Duration.ofMinutes(5), Duration.ofSeconds(30), 2, 2, 4, 20, 100, 2));

    @Test
    void forEachItem_reportsEveryProgressStepAndOnceAtTheEnd() {
        when(context.remaining()).thenReturn(10L);
        List<String> handled = new ArrayList<>();

        runner.forEachItem(context, List.of("a", "b", "c"), Function.identity(), handled::add, (item, failure) -> {
        });

        assertThat(handled).containsExactly("a", "b", "c");
        InOrder order = inOrder(context);
        order.verify(context).reportProgress(2, 0);
        order.verify(context).reportProgress(1, 0);
    }

    @Test
    void forEachItem_recordsAFailedItemAndGoesOn() {
        when(context.remaining()).thenReturn(10L);
        List<String> logged = new ArrayList<>();

        runner.forEachItem(context, List.of("bad", "good"), Function.identity(), item -> {
            if (item.equals("bad")) {
                throw new IllegalStateException("broken");
            }
        }, (item, failure) -> logged.add(item));

        assertThat(logged).containsExactly("bad");
        verify(context).recordItemError("bad", "broken");
        verify(context).reportProgress(1, 1);
    }

    @Test
    void forEachItem_stopsAtTheRemainingBudget() {
        when(context.remaining()).thenReturn(1L);
        List<String> handled = new ArrayList<>();

        runner.forEachItem(context, List.of("a", "b"), Function.identity(), handled::add, (item, failure) -> {
        });

        assertThat(handled).containsExactly("a");
        verify(context).reportProgress(1, 0);
    }

    @Test
    void forEachItem_stopsWhenTheJobIsCancelled() {
        when(context.remaining()).thenReturn(10L);
        when(context.cancelRequested()).thenReturn(false, true);
        List<String> handled = new ArrayList<>();

        runner.forEachItem(context, List.of("a", "b"), Function.identity(), handled::add, (item, failure) -> {
        });

        assertThat(handled).containsExactly("a");
    }

    @Test
    void forEachChunk_asksForNoMoreThanTheRemainingBudgetAndSavesTheCursorBeforeReporting() {
        UUID first = new UUID(0, 1);
        UUID second = new UUID(0, 2);
        when(context.remaining()).thenReturn(1L, 1L, 0L);
        List<Integer> sizes = new ArrayList<>();
        ChunkPlan<UUID> plan = ChunkPlan.<UUID>builder()
                .startAfter(first)
                .chunkSize(5)
                .limitedToRemaining(true)
                .nextChunk((after, size) -> {
                    sizes.add(size);
                    return List.of(second);
                })
                .idOf(Function.identity())
                .checkpoint(UUID::toString)
                .build();

        runner.forEachChunk(context, plan, chunk -> new ChunkResult(1, 0));

        assertThat(sizes).containsExactly(1);
        InOrder order = inOrder(context);
        order.verify(context).saveCheckpoint(second.toString());
        order.verify(context).reportProgress(1, 0);
    }

    @Test
    void forEachChunk_stopsWhenNoItemsAreLeft() {
        ChunkPlan<UUID> plan = ChunkPlan.<UUID>builder()
                .chunkSize(5)
                .nextChunk((after, size) -> List.of())
                .idOf(Function.identity())
                .build();

        runner.forEachChunk(context, plan, chunk -> new ChunkResult(chunk.size(), 0));

        verify(context, never()).reportProgress(org.mockito.ArgumentMatchers.anyLong(),
                org.mockito.ArgumentMatchers.anyLong());
    }

    @Test
    void eachItemInParallel_recordsTheCauseOfAFailedItem() {
        try (ExecutorService pool = Executors.newFixedThreadPool(2)) {
            ChunkResult result = runner.eachItemInParallel(context, pool, List.of("bad", "good"), item -> {
                if (item.equals("bad")) {
                    throw new IllegalStateException("broken");
                }
                return item;
            }, (item, value) -> {
            }, Function.identity(), (item, failure) -> {
            }, "interrupted");

            assertThat(result).isEqualTo(new ChunkResult(1, 1));
        }
        verify(context).recordItemError("bad", "broken");
    }

    @Test
    void eachItemInParallel_aRefusedAccountReportsWhatIsDoneAndFailsTheJob() {
        try (ExecutorService pool = Executors.newSingleThreadExecutor()) {
            assertThatThrownBy(() -> runner.eachItemInParallel(context, pool, List.of("good", "refused"), item -> {
                if (item.equals("refused")) {
                    throw new ProviderAccountException("DeepInfra", 402, "no credit");
                }
                return item;
            }, (item, value) -> {
            }, Function.identity(), (item, failure) -> {
            }, "interrupted")).isInstanceOf(ProviderAccountException.class);
        }
        verify(context).reportProgress(1, 0);
        verify(context, never()).recordItemError(any(), any());
    }

    @Test
    void runOnce_runsTheStepOnlyWhenSomethingRemains() {
        when(context.remaining()).thenReturn(0L);

        runner.runOnce(context, () -> {
            throw new AssertionError("must not run");
        });

        verify(context, never()).runLongStep(any());
    }
}
