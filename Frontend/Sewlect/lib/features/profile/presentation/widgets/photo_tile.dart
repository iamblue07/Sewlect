import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class PhotoTile extends StatelessWidget {
  const new({
    required this.image,
    this.selected = false,
    this.onPressed,
    this.semanticLabel,
    super.key,
  });

  static const double aspectRatio = 3 / 4;

  final ImageProvider image;
  final bool selected;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final colors = theme.colors;
    final radius = theme.radii.tile;
    final inner = theme.radii.smallTile;
    final tile = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: selected ? colors.azure : colors.white,
          width: theme.press.focusWidth,
        ),
        boxShadow: [
          if (selected) theme.shadows.selectedGlow else theme.shadows.soft,
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.s4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(inner),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Image(
              image: image,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
    final onPressed = this.onPressed;
    if (onPressed == null) {
      return Semantics(image: true, label: semanticLabel, child: tile);
    }
    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(radius),
      label: semanticLabel,
      selected: selected,
      haptic: SewlectHapticAction.select.feedback,
      child: tile,
    );
  }
}
