import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitSummaryBar extends StatelessWidget {
  const new({
    required this.outfit,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    super.key,
  });

  final Outfit outfit;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final engagement = outfit.engagement;
    final likeAction = engagement.likedByViewer
        ? l10n.feedUnlike
        : l10n.feedLike;
    final likes = l10n.outfitLikes(engagement.likeCount);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
      child: GlassSurface(
        radius: theme.radii.panel,
        padding: EdgeInsets.all(spacing.s12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            HorizontalHangTag(price: outfit.totalPrice),
            EngagementBar(
              liked: engagement.likedByViewer,
              saved: engagement.savedByViewer,
              likeCount: engagement.likeCount,
              likeLabel: '$likeAction, $likes',
              saveLabel: engagement.savedByViewer
                  ? l10n.feedUnsave
                  : l10n.feedSave,
              onLike: onToggleLike,
              onSave: onToggleSave,
              shareLabel: l10n.outfitShare,
              onShare: onShare,
            ),
          ],
        ),
      ),
    );
  }
}
