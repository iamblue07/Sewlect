import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/molecules/hang_tag/mini_hang_tag.dart';
import 'package:sewlect_ui/src/molecules/outfit_grid/compact_outfit_grid.dart';

class SavedTile extends StatelessWidget {
  const new({
    required this.photos,
    required this.price,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  final List<Widget> photos;
  final num price;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final spec = context.sewlect.savedTile;
    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(spec.frameRadius),
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: spec.aspectRatio,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              GlassSurface(
                radius: spec.frameRadius,
                stitched: false,
                padding: EdgeInsets.all(spec.framePadding),
                child: CompactOutfitGrid(tiles: photos),
              ),
              PositionedDirectional(
                end: -spec.tagEndOverhang,
                bottom: -spec.tagBottomOverhang,
                child: MiniHangTag(price: price),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
