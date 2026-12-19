import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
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
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedPage extends ConsumerStatefulWidget {
  const new({
    required this.onOpenOutfit,
    this.seasonAction,
    this.accountAction,
    super.key,
  });

  final ValueChanged<Outfit> onOpenOutfit;

  /// The season switch in the header. The app provides it so the header does
  /// not depend on how the setting is stored.
  final Widget? seasonAction;

  /// The person's avatar in the brand row. The app provides it so this feature
  /// does not import the profile feature.
  final Widget? accountAction;

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  bool _searchFocused = false;

  /// The feed was reset and the new one is still being built; the old one is
  /// out of sight meanwhile.
  bool _rebuilding = false;

  /// Pull to refresh: the old feed gives way to the building view at once. If
  /// the server refuses (a rate limit), the old feed comes back with a toast.
  Future<void> _reset() async {
    if (_rebuilding) {
      return;
    }
    setState(() => _rebuilding = true);
    final failure = await ref.read(feedControllerProvider.notifier).reset();
    if (!mounted || failure == null) {
      return;
    }
    setState(() => _rebuilding = false);
    ref.read(toastControllerProvider.notifier).showFailure(failure);
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(feedSearchControllerProvider);
    final searching = search is! FeedSearchIdle;

    return PollingVisibility(
      subject: 'feed',
      onVisibility: (visible) {
        if (visible) {
          unawaited(ref.read(feedControllerProvider.notifier).returned());
        }
      },
      child: _page(context, search, searching: searching),
    );
  }

  Widget _page(
    BuildContext context,
    FeedSearchState search, {
    required bool searching,
  }) {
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
                accountAction: widget.accountAction,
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
    ref.listen(feedControllerProvider, (previous, next) {
      if (_rebuilding && (previous?.isLoading ?? false) && !next.isLoading) {
        setState(() => _rebuilding = false);
      }
    });
    // The season setting was changed and the server threw the unseen feed
    // away: start again from the top, with the same building view as a pull
    // to refresh. The reset already happened, so it isn't asked for again.
    ref.listen(seasonFeedClearsProvider, (_, _) {
      if (_rebuilding) {
        return;
      }
      setState(() => _rebuilding = true);
      ref.invalidate(feedControllerProvider);
    });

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
      footer:
          state.loadingMore ||
              state.loadMoreFailure != null ||
              state.exhausted
          ? FeedEnd(
              loading: state.loadingMore,
              failure: state.loadMoreFailure,
              exhausted: state.exhausted,
              exhaustedAt: state.exhaustedAt,
              coolingDown: state.exhaustedAfterLookingAgain,
              onRetry: () => unawaited(controller.retryLoadMore()),
              onLookAgain: () => unawaited(controller.lookAgain()),
            )
          : null,
    );

    return FeedScrollView(
      seasonAction: widget.seasonAction,
      accountAction: widget.accountAction,
      onRefresh: () => unawaited(_reset()),
      onSearch: (prompt, {required forSomeoneElse}) => unawaited(
        ref
            .read(feedSearchControllerProvider.notifier)
            .search(prompt, forSomeoneElse: forSomeoneElse),
      ),
      onSearchFocusChanged: (focused) =>
          setState(() => _searchFocused = focused),
      slivers: [
        switch (feed) {
          _ when _rebuilding => const SliverFillRemaining(
            child: FeedLoadingView(building: true),
          ),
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
