import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/feed/presentation/state/feed_source_labels.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tag_sway.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/engagement_source_row.dart';
import 'package:sewlect/features/feed/presentation/widgets/outfit_item_photo.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

class OutfitCard extends ConsumerStatefulWidget {
  const new({
    required this.outfit,
    required this.layout,
    required this.onOpen,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    this.source,
    this.swingPending = false,
    this.onSwung,
    super.key,
  });

  final Outfit outfit;
  final OutfitGridLayout layout;
  final VoidCallback onOpen;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;

  /// Where the outfit came from. Null shows no chip: search results, lists.
  final FeedSource? source;
  final bool swingPending;
  final VoidCallback? onSwung;

  @override
  ConsumerState<OutfitCard> createState() => _OutfitCardState();
}

class _OutfitCardState extends ConsumerState<OutfitCard> {
  final HangTagController _tag = HangTagController();
  late bool _pending = widget.swingPending;
  bool _swing = false;
  bool _onScreen = false;
  FeedTagSway? _sway;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sway = FeedTagSway.maybeOf(context);
    if (sway != _sway) {
      _sway?.hide(_tag);
      _sway = sway;
      if (_onScreen) {
        sway?.show(_tag);
      }
    }
  }

  @override
  void didUpdateWidget(OutfitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.outfit.engagement.likedByViewer &&
        widget.outfit.engagement.likedByViewer) {
      _tag.push(context.sewlect.motion.tagLikePeak);
    }
  }

  @override
  void dispose() {
    _sway?.hide(_tag);
    _tag.dispose();
    super.dispose();
  }

  void _onVisibility(VisibilityInfo info) {
    if (!mounted) {
      return;
    }
    final onScreen = info.visibleFraction > 0;
    if (onScreen != _onScreen) {
      _onScreen = onScreen;
      if (onScreen) {
        _sway?.show(_tag);
      } else {
        _sway?.hide(_tag);
      }
    }
    if (!_pending || info.visibleFraction < FeedTuning.swingVisibleFraction) {
      return;
    }
    _pending = false;
    widget.onSwung?.call();
    setState(() => _swing = true);
  }

  @override
  Widget build(BuildContext context) {
    final outfit = widget.outfit;
    final layout = widget.layout;
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final imageFactory = ref.watch(productImageFactoryProvider);
    final items = outfit.itemsHeadToToe;
    final count = items.length;
    final percent = outfit.matchPercent;
    final price = SewlectPrice.format(outfit.totalPrice);
    final engagement = outfit.engagement;
    final source = widget.source;
    final summary = switch (percent) {
      final percent? => l10n.feedCardSummaryMatch(count, price, percent),
      null => l10n.feedCardSummary(count, price),
    };
    final bar = EngagementBar(
      liked: engagement.likedByViewer,
      saved: engagement.savedByViewer,
      likeCount: engagement.likeCount,
      likeLabel: engagement.likedByViewer ? l10n.feedUnlike : l10n.feedLike,
      saveLabel: engagement.savedByViewer ? l10n.feedUnsave : l10n.feedSave,
      onLike: widget.onToggleLike,
      onSave: widget.onToggleSave,
      shareLabel: l10n.outfitShare,
      onShare: widget.onShare,
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      onTap: widget.onOpen,
      label: source == null
          ? summary
          : l10n.feedCardWithSource(l10n.feedSourceLabel(source), summary),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        child: VisibilityDetector(
          key: ValueKey('swing-${outfit.outfitId}'),
          onVisibilityChanged: _onVisibility,
          child: GlassSurface(
            radius: theme.radii.card,
            padding: EdgeInsets.all(spacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: OutfitGrid(
                    layout: layout,
                    tiles: [
                      for (final item in items)
                        OutfitItemPhoto(
                          outfitId: outfit.outfitId,
                          item: item,
                          imageFactory: imageFactory,
                        ),
                    ],
                    tagSwing: _tag.swingDegrees,
                    tag: HangTag(
                      swing: _swing,
                      controller: _tag,
                      price: outfit.totalPrice,
                      percent: percent,
                      caption: percent == null
                          ? l10n.feedPiecesCaption(count)
                          : l10n.feedMatchCaption(count),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: spacing.s8,
                    end: spacing.s8,
                    top: spacing.s4,
                    bottom: spacing.s4,
                  ),
                  child: source == null
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: bar,
                        )
                      // The chip sits at the end of the row; when the row is
                      // too narrow (large text), it moves under the bar, at
                      // the end, and is never cut off.
                      : EngagementSourceRow(
                          spacing: spacing.s8,
                          runSpacing: spacing.s4,
                          leading: bar,
                          // The card's summary already starts with it.
                          trailing: ExcludeSemantics(
                            child: SewlectChip.display(
                              label: l10n.feedSourceLabel(source),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
