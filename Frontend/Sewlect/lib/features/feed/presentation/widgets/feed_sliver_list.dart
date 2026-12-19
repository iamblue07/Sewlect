import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_card.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSliverList extends StatelessWidget {
  const new({
    required this.entries,
    required this.onNearEnd,
    required this.onOpen,
    required this.hasSwung,
    required this.onSwung,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    this.header,
    this.footer,
    super.key,
  });

  final List<FeedEntry> entries;
  final VoidCallback onNearEnd;
  final ValueChanged<FeedEntry> onOpen;
  final bool Function(String outfitId) hasSwung;
  final ValueChanged<String> onSwung;
  final ValueChanged<String> onToggleLike;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<String> onShare;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final header = this.header;
    final footer = this.footer;
    final leading = header == null ? 0 : 1;
    final nearEndFrom = entries.length - FeedTuning.loadMoreLookahead;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s16,
        spacing.screenGutter,
        MediaQuery.paddingOf(context).bottom + spacing.s16,
      ),
      sliver: SliverList.separated(
        itemCount: leading + entries.length + (footer == null ? 0 : 1),
        separatorBuilder: (context, index) => SizedBox(height: spacing.s16),
        itemBuilder: (context, position) {
          final index = position - leading;
          if (index < 0) {
            return header ?? const SizedBox.shrink();
          }
          if (index >= entries.length) {
            return footer ?? const SizedBox.shrink();
          }
          if (index >= nearEndFrom) {
            SchedulerBinding.instance.addPostFrameCallback((_) => onNearEnd());
          }
          final entry = entries[index];
          final outfitId = entry.outfit.outfitId;
          return OutfitCard(
            key: ValueKey(outfitId),
            outfit: entry.outfit,
            source: entry.source,
            layout: entry.layout,
            onOpen: () => onOpen(entry),
            swingPending: !hasSwung(outfitId),
            onSwung: () => onSwung(outfitId),
            onToggleLike: () => onToggleLike(outfitId),
            onToggleSave: () => onToggleSave(outfitId),
            onShare: () => onShare(outfitId),
          );
        },
      ),
    );
  }
}
