import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/avatar/sewlect_avatar_size.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/stitched.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';

class SewlectAvatar extends StatelessWidget {
  const new({
    required this.name,
    required this.semanticLabel,
    this.size = SewlectAvatarSize.medium,
    super.key,
  });

  final String name;
  final String semanticLabel;
  final SewlectAvatarSize size;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final colors = theme.colors;
    final diameter = switch (size) {
      SewlectAvatarSize.small => spec.avatarSmall,
      SewlectAvatarSize.medium => spec.avatarMedium,
      SewlectAvatarSize.large => spec.avatarLarge,
    };
    final outline = RoundedRectOutline(theme.radii.pill);
    final initial = name.trim().characters.take(1).toString().toUpperCase();

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: CustomPaint(
          painter: OutlineShadowPainter(
            outline: outline,
            shadows: [theme.shadows.soft],
          ),
          child: CustomPaint(
            painter: OutlineSurfacePainter(
              outline: outline,
              color: colors.mist.withValues(alpha: spec.avatarFillOpacity),
              borderColor: colors.white,
              borderWidth: theme.glass.borderWidth,
              insetShadows: [theme.shadows.glassHighlight],
            ),
            foregroundPainter: Stitched.painter(
              context,
              outline: outline,
              compact: true,
            ),
            child: SizedBox.square(
              dimension: diameter,
              child: Center(
                child: Text(
                  initial,
                  textScaler: TextScaler.noScaling,
                  style: theme.text.title.copyWith(
                    color: colors.deepBlue,
                    fontSize: diameter * spec.avatarInitialFactor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
