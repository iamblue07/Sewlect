import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_controller.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_search_controller.dart';
import 'package:sewlect/features/feed/presentation/state/feed_search_state.dart';
import 'package:sewlect/features/feed/presentation/state/feed_state.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_end.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_loading_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_message_sliver.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_scroll_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_results.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_sliver_list.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_status_scrim.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedPage extends ConsumerStatefulWidget {
  const new({required this.onOpenOutfit, super.key});

  final ValueChanged<Outfit> onOpenOutfit;

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  bool _searchFocused = false;

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(feedSearchControllerProvider);
    final searching = search is! FeedSearchIdle;

    return PopScope(
      canPop: !searching && !_searchFocused,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        if (searching) {
          ref.read(feedSearchControllerProvider.notifier).reset();
        } else {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      child: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: searching,
              child: TickerMode(
                enabled: !searching,
                child: ExcludeFocus(
                  excluding: searching,
                  child: _browse(context),
                ),
              ),
            ),
            if (searching)
              FeedSearchResults(
                search: search,
                onOpenOutfit: widget.onOpenOutfit,
              ),
            const FeedStatusScrim(),
          ],
        ),
      ),
    );
  }

  Widget _browse(BuildContext context) {
    final feed = ref.watch(feedControllerProvider);
    final controller = ref.read(feedControllerProvider.notifier);
    final l10n = context.l10n;

    void reload() => ref.invalidate(feedControllerProvider);

    Widget list(FeedState state) => FeedSliverList(
      entries: state.entries,
      onNearEnd: () => unawaited(controller.loadMore()),
      onOpen: (entry) => widget.onOpenOutfit(entry.outfit),
      hasSwung: controller.hasSwung,
      onSwung: controller.markSwung,
      onToggleLike: (id) => unawaited(controller.toggleLike(id)),
      onToggleSave: (id) => unawaited(controller.toggleSave(id)),
      onShare: (id) =>
          unawaited(ref.read(outfitSharerProvider).share(id, l10n)),
      footer: state.loadingMore || state.loadMoreFailure != null
          ? FeedEnd(
              loading: state.loadingMore,
              failure: state.loadMoreFailure,
              onRetry: () => unawaited(controller.retryLoadMore()),
            )
          : null,
    );

    return FeedScrollView(
      onSearch: (prompt, {required forSomeoneElse}) => unawaited(
        ref
            .read(feedSearchControllerProvider.notifier)
            .search(prompt, forSomeoneElse: forSomeoneElse),
      ),
      onSearchFocusChanged: (focused) =>
          setState(() => _searchFocused = focused),
      slivers: [
        switch (feed) {
          AsyncValue(:final value?) when value.entries.isEmpty =>
            FeedMessageSliver(
              child: SewlectErrorState(
                message: l10n.feedEmpty,
                retryLabel: l10n.failureRetry,
                busyLabel: l10n.failureRetrying,
                retrying: feed.isLoading,
                onRetry: reload,
              ),
            ),
          AsyncValue(:final value?) => list(value),
          AsyncValue(:final error?) => FeedMessageSliver(
            child: FailureErrorState(
              error: error,
              retrying: feed.isLoading,
              onRetry: reload,
            ),
          ),
          _ => const SliverFillRemaining(child: FeedLoadingView()),
        },
      ],
    );
  }
}
