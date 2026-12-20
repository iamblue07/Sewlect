import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/enums/saved_segment.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/saved_list_controller.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_grid.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_skeleton_grid.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SavedSegmentView extends ConsumerWidget {
  const new({
    required this.segment,
    required this.onOpenOutfit,
    required this.onBrowseFeed,
    super.key,
  });

  final SavedSegment segment;
  final ValueChanged<Outfit> onOpenOutfit;
  final VoidCallback onBrowseFeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = savedListControllerProvider(segment);
    final list = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final l10n = context.l10n;

    Widget centered(Widget child) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.sewlect.spacing.screenGutter,
          context.sewlect.spacing.screenGutter,
          context.sewlect.spacing.screenGutter,
          MediaQuery.paddingOf(context).bottom,
        ),
        child: child,
      ),
    );

    return switch (list) {
      AsyncValue(:final value?) when value.outfits.isEmpty => centered(
        SewlectEmptyState(
          icon: switch (segment) {
            SavedSegment.saved => SewlectIconName.bookmark,
            SavedSegment.liked => SewlectIconName.heart,
          },
          title: switch (segment) {
            SavedSegment.saved => l10n.savedEmptyTitle,
            SavedSegment.liked => l10n.likedEmptyTitle,
          },
          message: switch (segment) {
            SavedSegment.saved => l10n.savedEmptyMessage,
            SavedSegment.liked => l10n.likedEmptyMessage,
          },
          actionLabel: l10n.savedBrowseFeed,
          onAction: onBrowseFeed,
        ),
      ),
      AsyncValue(:final value?) => SavedGrid(
        state: value.outfits,
        onOpen: onOpenOutfit,
        onNearEnd: () => unawaited(controller.loadMore()),
        onRetry: () => unawaited(controller.retryLoadMore()),
      ),
      AsyncValue(:final error?) => centered(
        FailureErrorState(
          error: error,
          retrying: list.isLoading,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
      _ => const SavedSkeletonGrid(),
    };
  }
}
