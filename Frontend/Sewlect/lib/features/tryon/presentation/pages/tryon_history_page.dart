import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/controllers/tryon_history_controller.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_history_state.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_tuning.dart';
import 'package:sewlect/features/tryon/presentation/widgets/tryon_tile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class TryonHistoryPage extends ConsumerWidget {
  const new({
    required this.onBack,
    required this.onOpen,
    required this.onBrowseFeed,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<TryonSummary> onOpen;
  final VoidCallback onBrowseFeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;
    final history = ref.watch(tryonHistoryControllerProvider);

    Widget centered(Widget child) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: child,
      ),
    );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectPageHeader(
            title: l10n.tryonHistoryTitle,
            backLabel: l10n.tryonBack,
            onBack: onBack,
          ),
          Expanded(
            child: switch (history) {
              AsyncValue(:final value?)
                  when value.items.isEmpty && value.nextPage == null =>
                centered(
                  SewlectEmptyState(
                    icon: SewlectIconName.hanger,
                    title: l10n.tryonHistoryEmptyTitle,
                    message: l10n.tryonHistoryEmpty,
                    actionLabel: l10n.tryonHistoryBrowse,
                    onAction: onBrowseFeed,
                  ),
                ),
              AsyncValue(:final value?) => _grid(context, ref, value),
              AsyncValue(:final error?) => centered(
                FailureErrorState(
                  error: error,
                  retrying: history.isLoading,
                  onRetry: () => ref.invalidate(tryonHistoryControllerProvider),
                ),
              ),
              _ => centered(
                SewlectProgressBar(
                  value: null,
                  semanticLabel: l10n.tryonHistoryLoading,
                ),
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, WidgetRef ref, TryonHistoryState state) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final spec = theme.profile;
    final controller = ref.read(tryonHistoryControllerProvider.notifier);
    final items = state.items;
    final failure = state.loadMoreFailure;
    final nearEndFrom = items.length - TryonTuning.historyLoadMoreLookahead;

    void loadMore() => SchedulerBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        unawaited(controller.loadMore());
      }
    });

    if (items.isEmpty && failure == null) {
      loadMore();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth -
                spacing.screenGutter * 2 -
                spec.imageTileGap * (spec.gridColumns - 1)) /
            spec.gridColumns;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s12,
                spacing.screenGutter,
                spacing.s16,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: spec.gridColumns,
                  crossAxisSpacing: spec.imageTileGap,
                  mainAxisSpacing: spec.gridRowGap,
                  mainAxisExtent: SewlectImageTile.heightFor(context, width),
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  if (index >= nearEndFrom && state.nextPage != null) {
                    loadMore();
                  }
                  final tryon = items[index];
                  return TryonTile(
                    key: ValueKey(tryon.id),
                    tryon: tryon,
                    onOpen: onOpen,
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenGutter,
                  0,
                  spacing.screenGutter,
                  MediaQuery.paddingOf(context).bottom + spacing.s16,
                ),
                child: failure != null
                    ? FailureErrorState(
                        error: failure,
                        retrying: state.loadingMore,
                        onRetry: () => unawaited(controller.retryLoadMore()),
                        compact: true,
                      )
                    : state.loadingMore
                    ? SewlectProgressBar(
                        value: null,
                        semanticLabel: context.l10n.tryonHistoryLoading,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        );
      },
    );
  }
}
