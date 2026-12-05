import 'dart:async';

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

class TryonHistoryStrip extends ConsumerStatefulWidget {
  const new({
    required this.selected,
    required this.onSeeAll,
    required this.onOpen,
    required this.onBrowseFeed,
    super.key,
  });

  final bool selected;
  final VoidCallback onSeeAll;
  final ValueChanged<TryonSummary> onOpen;
  final VoidCallback onBrowseFeed;

  @override
  ConsumerState<TryonHistoryStrip> createState() => _TryonHistoryStripState();
}

class _TryonHistoryStripState extends ConsumerState<TryonHistoryStrip> {
  @override
  void didUpdateWidget(TryonHistoryStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
          unawaited(
            ref.read(tryonHistoryControllerProvider.notifier).refresh(),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = ref.watch(tryonHistoryControllerProvider);
    final count = history.value?.totalCount ?? 0;
    final several = count > 1;

    return SewlectSectionCard(
      title: l10n.tryonHistoryTitle,
      subtitle: several ? l10n.tryonHistoryCount(count) : null,
      trailing: several
          ? SewlectButton.text(
              label: l10n.tryonSeeAll,
              size: SewlectButtonSize.compact,
              onPressed: widget.onSeeAll,
            )
          : null,
      child: switch (history) {
        AsyncValue(:final value?) => _content(context, value),
        AsyncValue(:final error?) => FailureErrorState(
          error: error,
          retrying: history.isLoading,
          onRetry: () => ref.invalidate(tryonHistoryControllerProvider),
          compact: true,
        ),
        _ => _rail(
          context,
          count: 3,
          itemBuilder: (_) => const SewlectImageTile.skeleton(),
        ),
      },
    );
  }

  Widget _content(BuildContext context, TryonHistoryState state) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final items = state.items.take(TryonTuning.historyStripCount).toList();

    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tryonHistoryEmpty, style: theme.text.bodyMuted),
          SizedBox(height: theme.spacing.s12),
          SewlectButton.secondary(
            label: l10n.tryonHistoryBrowse,
            size: SewlectButtonSize.compact,
            onPressed: widget.onBrowseFeed,
          ),
        ],
      );
    }
    return _rail(
      context,
      count: items.length,
      itemBuilder: (index) => TryonTile(
        key: ValueKey(items[index].id),
        tryon: items[index],
        onOpen: widget.onOpen,
      ),
    );
  }

  Widget _rail(
    BuildContext context, {
    required int count,
    required Widget Function(int index) itemBuilder,
  }) {
    final spec = context.sewlect.profile;
    return SizedBox(
      height: SewlectImageTile.heightFor(context, spec.imageTileWidth),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, _) => SizedBox(width: spec.imageTileGap),
        itemBuilder: (_, index) =>
            SizedBox(width: spec.imageTileWidth, child: itemBuilder(index)),
      ),
    );
  }
}
