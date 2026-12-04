import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/outfit/data/repositories/outfit_repository_provider.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_replacements.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_replacement.dart';
import 'package:sewlect/features/social/social.dart';

part 'outfit_overview_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class OutfitOverviewController extends _$OutfitOverviewController {
  late final EngagementToggler _toggler = EngagementToggler(
    ref: ref,
    read: (_) => state.value?.engagement,
    write: _updateEngagement,
  );

  @override
  Future<Outfit> build(String outfitId, Outfit? initial) async {
    final repository = ref.watch(outfitRepositoryProvider);
    listenToOutfitReplacements(ref, _follow);
    return initial ?? await repository.getOutfit(outfitId);
  }

  Future<void> toggleLike() => _toggle(EngagementToggle.like);

  Future<void> toggleSave() => _toggle(EngagementToggle.save);

  Future<void> _toggle(EngagementToggle toggle) =>
      _toggler.toggle(state.value?.outfitId ?? outfitId, toggle);

  void _follow(OutfitReplacement replacement) {
    final current = state.value;
    if (current != null &&
        current.outfitId == replacement.previousId &&
        current != replacement.next) {
      state = AsyncData(replacement.next);
    }
  }

  void _updateEngagement(
    String outfitId,
    Engagement Function(Engagement) change,
  ) {
    final current = state.value;
    if (!ref.mounted || current == null || current.outfitId != outfitId) {
      return;
    }
    final next = current.copyWith(engagement: change(current.engagement));
    state = AsyncData(next);
    ref.read(outfitReplacementsProvider.notifier).replace(outfitId, next);
  }
}
