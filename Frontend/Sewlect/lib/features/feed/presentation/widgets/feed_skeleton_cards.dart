import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSkeletonCards extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var card = 0; card < FeedTuning.skeletonCards; card++) ...[
          if (card > 0) SizedBox(height: spacing.s16),
          const _SkeletonCard(),
        ],
      ],
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    const layout = OutfitGridLayout.hero3;
    return GlassSurface(
      radius: theme.radii.card,
      padding: EdgeInsets.all(spacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutfitGrid(
            layout: layout,
            tiles: [
              for (var tile = 0; tile < layout.tileCount; tile++)
                SewlectSkeleton.box(
                  height: double.infinity,
                  radius: theme.radii.tile,
                ),
            ],
            tag: SewlectSkeleton.box(
              width: theme.hangTag.width,
              height: theme.outfitGrid.lowRowHeight,
              radius: theme.radii.smallTile,
            ),
          ),
          SizedBox(
            height: theme.press.minTouchTarget,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: spacing.s8),
                child: SewlectSkeleton.box(
                  width: theme.press.minTouchTarget * 2,
                  height: theme.iconButton.plainIconSize,
                  radius: theme.radii.pill,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
