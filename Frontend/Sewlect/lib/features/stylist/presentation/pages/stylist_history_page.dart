import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/features/stylist/domain/models/conversation_summary.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_history_controller.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_tuning.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_history_entry.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_loading_view.dart';
import 'package:sewlect/features/stylist/presentation/widgets/stylist_top_bar.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistHistoryPage extends ConsumerWidget {
  const new({
    required this.onBack,
    required this.onOpenChat,
    required this.onStartChat,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onOpenChat;
  final VoidCallback onStartChat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(stylistHistoryControllerProvider);
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;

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
          StylistTopBar(
            title: l10n.stylistHistoryTitle,
            leading: SewlectIconButton.glass(
              icon: SewlectIconName.back,
              semanticLabel: l10n.stylistBack,
              onPressed: onBack,
            ),
          ),
          Expanded(
            child: switch (history) {
              AsyncValue(:final value?) when value.isEmpty => centered(
                SewlectEmptyState(
                  icon: SewlectIconName.history,
                  title: l10n.stylistHistoryEmptyTitle,
                  message: l10n.stylistHistoryEmpty,
                  actionLabel: l10n.stylistStartChat,
                  onAction: onStartChat,
                ),
              ),
              AsyncValue(:final value?) => _list(context, ref, value),
              AsyncValue(isLoading: false, :final error?) => centered(
                FailureErrorState(
                  error: error,
                  retrying: false,
                  onRetry: () =>
                      ref.invalidate(stylistHistoryControllerProvider),
                ),
              ),
              _ => const StylistLoadingView(),
            },
          ),
        ],
      ),
    );
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    PagedListState<ConversationSummary> state,
  ) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final controller = ref.read(stylistHistoryControllerProvider.notifier);
    final failure = state.loadMoreFailure;
    final footer = state.loadingMore || failure != null;
    final nearEndFrom = state.items.length - StylistTuning.loadMoreLookahead;

    void loadMore() => SchedulerBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        unawaited(controller.loadMore());
      }
    });

    if (state.items.isEmpty && !footer) {
      loadMore();
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s12,
        spacing.screenGutter,
        MediaQuery.paddingOf(context).bottom + spacing.s16,
      ),
      itemCount: state.items.length + (footer ? 1 : 0),
      separatorBuilder: (context, index) => SizedBox(height: spacing.s12),
      itemBuilder: (context, index) {
        if (index >= state.items.length) {
          return failure != null
              ? FailureErrorState(
                  error: failure,
                  retrying: state.loadingMore,
                  onRetry: () => unawaited(controller.retryLoadMore()),
                )
              : Center(
                  child: ShimmeringOrb(
                    size: theme.stylist.resultsOrbSize,
                    shimmering: true,
                  ),
                );
        }
        if (index >= nearEndFrom) {
          loadMore();
        }
        final summary = state.items[index];
        return StylistHistoryEntry(
          key: ValueKey(summary.id),
          summary: summary,
          onOpen: () => onOpenChat(summary.id),
          onDelete: () => unawaited(_delete(context, ref, summary.id)),
        );
      },
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String conversationId,
  ) async {
    final l10n = context.l10n;
    final controller = ref.read(stylistHistoryControllerProvider.notifier);
    final confirmed = await showSewlectSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (sheet) => SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.stylistDeleteAction,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        secondary: SewlectSheetAction(
          label: l10n.stylistDeleteKeep,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        child: Text(
          l10n.stylistDeleteConfirm,
          style: sheet.sewlect.text.titleSmall,
          textAlign: TextAlign.center,
        ),
      ),
    );
    if (confirmed ?? false) {
      await controller.delete(conversationId);
    }
  }
}
