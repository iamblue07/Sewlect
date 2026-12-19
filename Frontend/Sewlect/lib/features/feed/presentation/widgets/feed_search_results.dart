import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/presentation/controllers/feed_search_controller.dart';
import 'package:sewlect/features/feed/presentation/state/feed_search_state.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_message_sliver.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_scroll_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_message.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_summary.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_searching_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_sliver_list.dart';
import 'package:sewlect/features/outfit/outfit.dart';

class FeedSearchResults extends ConsumerWidget {
  const new({
    required this.search,
    required this.onOpenOutfit,
    this.accountAction,
    super.key,
  });

  final FeedSearchState search;
  final ValueChanged<Outfit> onOpenOutfit;
  final Widget? accountAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(feedSearchControllerProvider.notifier);
    final l10n = context.l10n;

    Widget view({
      required List<Widget> slivers,
      required int run,
      required FeedSearchState search,
    }) {
      final (prompt, forSomeoneElse) = switch (search) {
        FeedSearchInProgress(:final prompt, :final forSomeoneElse) ||
        FeedSearchLoaded(:final prompt, :final forSomeoneElse) ||
        FeedSearchFailed(
          :final prompt,
          :final forSomeoneElse,
        ) => (prompt, forSomeoneElse),
        FeedSearchIdle() => (null, false),
      };
      return FeedScrollView(
        key: ValueKey(run),
        prompt: prompt,
        forSomeoneElse: forSomeoneElse,
        busy: search is FeedSearchInProgress,
        onReset: controller.reset,
        accountAction: accountAction,
        onSearch: (prompt, {required forSomeoneElse}) => unawaited(
          controller.search(prompt, forSomeoneElse: forSomeoneElse),
        ),
        slivers: slivers,
      );
    }

    return switch (search) {
      FeedSearchIdle() => const SizedBox.shrink(),
      FeedSearchInProgress(:final run, :final stage) => view(
        run: run,
        search: search,
        slivers: [SliverToBoxAdapter(child: FeedSearchingView(stage: stage))],
      ),
      FeedSearchLoaded(:final run, :final entries) when entries.isEmpty => view(
        run: run,
        search: search,
        slivers: [
          FeedMessageSliver(
            child: FeedSearchMessage(
              message: l10n.feedSearchNoMatches,
              onBack: controller.reset,
            ),
          ),
        ],
      ),
      FeedSearchLoaded(
        :final run,
        :final entries,
        :final forSomeoneElse,
        :final fallback,
        :final relaxedRules,
      ) =>
        view(
          run: run,
          search: search,
          slivers: [
            FeedSliverList(
              entries: entries,
              header: FeedSearchSummary(
                count: entries.length,
                forSomeoneElse: forSomeoneElse,
                fallback: fallback,
                relaxedRules: relaxedRules,
              ),
              onNearEnd: () {},
              onOpen: (entry) => onOpenOutfit(entry.outfit),
              hasSwung: controller.hasSwung,
              onSwung: controller.markSwung,
              onToggleLike: (id) => unawaited(controller.toggleLike(id)),
              onToggleSave: (id) => unawaited(controller.toggleSave(id)),
              onShare: (id) =>
                  unawaited(ref.read(outfitSharerProvider).share(id, l10n)),
            ),
          ],
        ),
      FeedSearchFailed(:final run, :final failure) => view(
        run: run,
        search: search,
        slivers: [
          FeedMessageSliver(
            child: switch (failure) {
              RateLimitedFailure() => FeedSearchMessage(
                message: l10n.feedSearchRateLimited,
                onBack: controller.reset,
              ),
              _ => FeedSearchMessage(
                message: l10n.feedSearchFailed,
                correlationId: failure.correlationId,
                onRetry: () => unawaited(controller.retry()),
                onBack: controller.reset,
              ),
            },
          ),
        ],
      ),
    };
  }
}
