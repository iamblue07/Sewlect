import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/outfit/data/repositories/outfit_repository_provider.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';
import 'package:sewlect/features/outfit/domain/models/refine_prompt.dart';
import 'package:sewlect/features/outfit/domain/repositories/outfit_repository.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_replacements.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_page_state.dart';
import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';
import 'package:sewlect/features/outfit/presentation/state/rail_refinement.dart';
import 'package:sewlect/features/social/social.dart';

part 'outfit_page_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class OutfitPageController extends _$OutfitPageController {
  late final EngagementToggler _toggler = EngagementToggler(
    ref: ref,
    read: (_) => state.value?.outfit.engagement,
    write: _updateEngagement,
  );
  int _refinementCount = 0;

  @override
  Future<OutfitPageState> build(String outfitId, Outfit? initial) async {
    final repository = ref.watch(outfitRepositoryProvider);
    final outfit = initial ?? await repository.getOutfit(outfitId);
    unawaited(Future<void>(loadRails));
    return OutfitPageState(outfit: outfit);
  }

  Future<void> loadRails() async {
    if (!ref.mounted) {
      return;
    }
    final current = state.value;
    if (current == null || current.railsLoaded) {
      return;
    }
    try {
      final rails = await ref
          .read(outfitRepositoryProvider)
          .getRails(current.outfit.outfitId);
      _update((latest) => latest.copyWith(rails: rails.rails));
    } on AppFailure catch (error) {
      _update((latest) => latest.copyWith(railsFailure: error));
    }
  }

  Future<void> retryRails() async {
    _update((latest) => latest.copyWith(railsFailure: null));
    await loadRails();
  }

  Future<void> seeMore(GarmentRole role) async {
    final current = state.value;
    if (current == null ||
        current.expanded.contains(role) ||
        current.loadingMore.contains(role)) {
      return;
    }
    final rail = current.rails?.where((rail) => rail.role == role).firstOrNull;
    if (rail == null) {
      return;
    }
    _update(
      (latest) => latest.copyWith(loadingMore: {...latest.loadingMore, role}),
    );
    final repository = ref.read(outfitRepositoryProvider);
    final outfitId = current.outfit.outfitId;
    try {
      final alternatives = switch (rail.itemId) {
        final itemId? => await repository.itemAlternatives(outfitId, itemId),
        null => await repository.slotAlternatives(outfitId, role),
      };
      _update(
        (latest) => latest.copyWith(
          loadingMore: {...latest.loadingMore}..remove(role),
          expanded: {...latest.expanded, role},
          rails: [
            for (final rail in latest.rails ?? const <Rail>[])
              if (rail.role == role)
                rail.copyWith(alternatives: alternatives)
              else
                rail,
          ],
        ),
      );
    } on AppFailure catch (error) {
      _update(
        (latest) =>
            latest.copyWith(loadingMore: {...latest.loadingMore}..remove(role)),
      );
      _showFailure(error);
    }
  }

  void openMenu(GarmentRole role) => _update(
    (latest) =>
        latest.menuRole == role ? latest : latest.copyWith(menuRole: role),
  );

  void closeMenu(GarmentRole role) => _update(
    (latest) =>
        latest.menuRole == role ? latest.copyWith(menuRole: null) : latest,
  );

  Future<void> refineWithQuick(GarmentRole role, QuickRefinement refinement) {
    final rail = _railOf(role);
    if (rail == null) {
      return Future.value();
    }
    closeMenu(role);
    final prompt = refinement.prompt(
      role: role,
      pieceName: rail.current?.productName,
    );
    if (prompt == null) {
      _applyCheaper(rail);
      return Future.value();
    }
    return _refine(
      rail,
      RefinementSource.quick(refinement: refinement),
      RefinePrompt(prompt),
    );
  }

  Future<void> refineWithDescription(GarmentRole role, RefinePrompt prompt) {
    final rail = _railOf(role);
    if (rail == null) {
      return Future.value();
    }
    closeMenu(role);
    return _refine(
      rail,
      RefinementSource.described(text: prompt.value),
      prompt,
    );
  }

  void clearRefinement(GarmentRole role) => _setRefinement(role, null);

  Future<Outfit?> swap(String itemId, String productId) => _edit(
    (repository, outfitId) => repository.swap(outfitId, itemId, productId),
  );

  Future<Outfit?> remove(String itemId) =>
      _edit((repository, outfitId) => repository.remove(outfitId, itemId));

  Future<Outfit?> add(GarmentRole role, String productId) => _edit(
    (repository, outfitId) => repository.add(outfitId, role, productId),
  );

  Future<void> toggleLike() => _toggler.toggle(
    state.value?.outfit.outfitId ?? outfitId,
    EngagementToggle.like,
  );

  Future<void> toggleSave() => _toggler.toggle(
    state.value?.outfit.outfitId ?? outfitId,
    EngagementToggle.save,
  );

  Rail? _railOf(GarmentRole role) =>
      state.value?.rails?.where((rail) => rail.role == role).firstOrNull;

  bool _isPending(GarmentRole role, int id) =>
      ref.mounted && state.value?.refinements[role]?.id == id;

  void _setRefinement(GarmentRole role, RailRefinement? refinement) =>
      _update((latest) {
        final refinements = {...latest.refinements};
        if (refinement == null) {
          refinements.remove(role);
        } else {
          refinements[role] = refinement;
        }
        return latest.copyWith(refinements: refinements);
      });

  void _applyCheaper(Rail rail) {
    final ceiling = rail.current?.basePrice;
    final cheaper = [
      for (final alternative in rail.alternatives)
        if (ceiling == null || alternative.basePrice < ceiling) alternative,
    ]..sort((a, b) => a.basePrice.compareTo(b.basePrice));
    _setRefinement(
      rail.role,
      RailRefinement(
        id: ++_refinementCount,
        source: const RefinementSource.quick(
          refinement: QuickRefinement.cheaper,
        ),
        alternatives: cheaper,
      ),
    );
  }

  Future<void> _refine(
    Rail rail,
    RefinementSource source,
    RefinePrompt prompt,
  ) async {
    final current = state.value;
    final role = rail.role;
    final previous = current?.refinements[role];
    if (current == null || (previous?.loading ?? false)) {
      return;
    }
    final id = ++_refinementCount;
    _setRefinement(
      role,
      RailRefinement(
        id: id,
        source: source,
        alternatives: const [],
        loading: true,
      ),
    );
    final repository = ref.read(outfitRepositoryProvider);
    final outfitId = current.outfit.outfitId;
    try {
      final alternatives = switch (rail.itemId) {
        final itemId? => await repository.refine(outfitId, itemId, prompt),
        null => await repository.refineEmptySlot(outfitId, role, prompt),
      };
      if (_isPending(role, id)) {
        _setRefinement(
          role,
          RailRefinement(id: id, source: source, alternatives: alternatives),
        );
      }
    } on AppFailure catch (error) {
      if (_isPending(role, id)) {
        _setRefinement(role, previous);
        _showRefineFailure(error);
      }
    }
  }

  Future<Outfit?> _edit(
    Future<Outfit> Function(OutfitRepository repository, String outfitId) call,
  ) async {
    final current = state.value;
    if (current == null || current.editing) {
      return null;
    }
    _update((latest) => latest.copyWith(editing: true));
    try {
      final next = await call(
        ref.read(outfitRepositoryProvider),
        current.outfit.outfitId,
      );
      if (!ref.mounted) {
        return null;
      }
      _update((latest) => latest.copyWith(editing: false));
      ref
          .read(outfitReplacementsProvider.notifier)
          .replace(current.outfit.outfitId, next);
      return next;
    } on AppFailure catch (error) {
      _update((latest) => latest.copyWith(editing: false));
      _showFailure(error);
      return null;
    }
  }

  void _updateEngagement(
    String outfitId,
    Engagement Function(Engagement) change,
  ) {
    _update(
      (latest) => latest.copyWith(
        outfit: latest.outfit.copyWith(
          engagement: change(latest.outfit.engagement),
        ),
      ),
    );
    final outfit = state.value?.outfit;
    if (outfit != null && ref.mounted) {
      ref.read(outfitReplacementsProvider.notifier).replace(outfitId, outfit);
    }
  }

  void _update(OutfitPageState Function(OutfitPageState latest) change) {
    final latest = state.value;
    if (!ref.mounted || latest == null) {
      return;
    }
    state = AsyncData(change(latest));
  }

  void _showFailure(AppFailure error) {
    if (ref.mounted) {
      ref.read(toastControllerProvider.notifier).showFailure(error);
    }
  }

  void _showRefineFailure(AppFailure error) {
    if (!ref.mounted) {
      return;
    }
    final toasts = ref.read(toastControllerProvider.notifier);
    switch (error) {
      case RateLimitedFailure():
        toasts.showFailure(error);
      default:
        toasts.show(
          (l10n) => l10n.outfitRefineFailed,
          tone: ToastTone.error,
          correlationId: error.correlationId,
        );
    }
  }
}
