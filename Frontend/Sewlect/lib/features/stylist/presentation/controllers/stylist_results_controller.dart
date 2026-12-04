import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';
import 'package:sewlect/features/stylist/data/repositories/stylist_repository_provider.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_handoff_provider.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_results_state.dart';

part 'stylist_results_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class StylistResultsController extends _$StylistResultsController {
  final Set<String> _swung = {};
  late final EngagementToggler _toggler = EngagementToggler(
    ref: ref,
    read: _engagementOf,
    write: _updateEngagement,
  );

  @override
  Future<StylistResultsState> build(String conversationId) async {
    _swung.clear();
    listenToOutfitReplacements(ref, _replace);
    final repository = ref.watch(stylistRepositoryProvider);
    final results =
        ref.read(stylistHandoffProvider).takeResults(conversationId) ??
        await repository.results(conversationId);
    final search = results.searches.firstOrNull;
    final outfits = {
      for (final outfit in results.outfits) outfit.outfitId: outfit,
    };
    return StylistResultsState(
      title: search?.title,
      forSomeoneElse: search?.forSomeoneElse ?? false,
      entries: FeedEntries.append(const [], outfits.values),
    );
  }

  Future<void> toggleLike(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.like);

  Future<void> toggleSave(String outfitId) =>
      _toggler.toggle(outfitId, EngagementToggle.save);

  bool hasSwung(String outfitId) => _swung.contains(outfitId);

  void markSwung(String outfitId) {
    _swung.add(outfitId);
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
}
