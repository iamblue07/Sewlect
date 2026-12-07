import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/feed/data/repositories/feed_repository_provider.dart';
import 'package:sewlect/features/feed/domain/models/feed_item.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entries.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';
import 'package:sewlect/features/feed/presentation/state/feed_state.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';

part 'feed_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class FeedController extends _$FeedController {
  final Set<String> _swung = {};
  late final EngagementToggler _toggler = EngagementToggler(
    ref: ref,
    read: _engagementOf,
    write: _updateEngagement,
  );

  @override
  Future<FeedState> build() async {
    _swung.clear();
    listenToOutfitReplacements(ref, _replace);
    final batch = await ref.watch(feedRepositoryProvider).page();
    return FeedState(
      entries: _append(const [], batch.items),
      nextCursor: batch.nextCursor,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        current.loadingMore ||
        current.reachedEnd ||
        current.loadMoreFailure != null) {
      return;
    }
    await _loadFrom(current);
  }

  Future<void> retryLoadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || current.reachedEnd) {
      return;
    }
    await _loadFrom(current);
  }

  /// Throws the feed away and builds it again. When the server refuses (a rate
  /// limit) the feed stays as it was and the failure is returned.
  Future<AppFailure?> reset() async {
    try {
      await ref.read(feedRepositoryProvider).reset();
    } on AppFailure catch (failure) {
      return failure;
    }
    if (ref.mounted) {
      ref.invalidateSelf();
    }
    return null;
  }

  Future<void> toggleLike(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.like);

  Future<void> toggleSave(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.save);

  bool hasSwung(String outfitId) => _swung.contains(outfitId);

  void markSwung(String outfitId) {
    _swung.add(outfitId);
  }

  Future<void> _loadFrom(FeedState current) async {
    final cursor = current.nextCursor;
    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    try {
      final batch = await ref.read(feedRepositoryProvider).page(cursor: cursor);
      if (!ref.mounted) {
        return;
      }
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          entries: _append(latest.entries, batch.items),
          nextCursor: batch.nextCursor,
          loadingMore: false,
        ),
      );
    } on AppFailure catch (error) {
      if (!ref.mounted) {
        return;
      }
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(loadingMore: false, loadMoreFailure: error),
      );
    }
  }

  void _replace(OutfitReplacement replacement) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final entries = FeedEntries.replace(current.entries, replacement);
    if (entries == null) {
      return;
    }
    if (_swung.remove(replacement.previousId)) {
      _swung.add(replacement.next.outfitId);
    }
    state = AsyncData(current.copyWith(entries: entries));
  }

  Engagement? _engagementOf(String outfitId) => FeedEntries.outfitOf(
    state.value?.entries ?? const [],
    outfitId,
  )?.engagement;

  void _updateEngagement(
    String outfitId,
    Engagement Function(Engagement) change,
  ) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final entries = FeedEntries.withEngagement(
      current.entries,
      outfitId,
      change,
    );
    state = AsyncData(current.copyWith(entries: entries));
    final outfit = FeedEntries.outfitOf(entries, outfitId);
    if (outfit != null) {
      ref.read(outfitReplacementsProvider.notifier).replace(outfitId, outfit);
    }
  }

  List<FeedEntry> _append(List<FeedEntry> existing, List<FeedItem> items) =>
      FeedEntries.append(existing, [for (final item in items) item.outfit]);
}
