import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/avatar/sewlect_avatar_size.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/materials/stitch/stitched.dart';
import 'package:sewlect_ui/src/materials/surface/outline_shadow_painter.dart';
import 'package:sewlect_ui/src/materials/surface/outline_surface_painter.dart';
import 'package:sewlect_ui/src/molecules/framed_image/framed_image.dart';

class SewlectAvatar extends StatelessWidget {
  const new({
    required this.name,
    required this.semanticLabel,
    this.size = SewlectAvatarSize.medium,
    this.image,
    this.busy = false,
    this.busyLabel,
    this.showEditBadge = false,
    this.onImageError,
    this.onPressed,
    super.key,
  });

  final String name;
  final String semanticLabel;
  final SewlectAvatarSize size;
  final ImageProvider? image;
  final bool busy;
  final String? busyLabel;
  final bool showEditBadge;
  final VoidCallback? onImageError;
  final VoidCallback? onPressed;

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
    final image = this.image;

    final disc = CustomPaint(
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
        child: RunningStitch(
          outline: outline,
          inset: theme.stitch.compactInset,
          color: colors.seam,
          strokeWidth: theme.stitch.width,
          running: busy,
          child: SizedBox.square(
            dimension: diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  initial,
                  textScaler: TextScaler.noScaling,
                  style: theme.text.title.copyWith(
                    color: colors.deepBlue,
                    fontSize: diameter * spec.avatarInitialFactor,
                  ),
                ),
                if (image != null)
                  Padding(
                    padding: EdgeInsets.all(spec.avatarImageInset),
                    child: ClipOval(
                      child: FramedImage(
                        image: image,
                        fit: BoxFit.cover,
                        onError: onImageError,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    final visual = showEditBadge
        ? SizedBox.square(
            dimension: diameter,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: disc),
                Positioned(
                  right: -spec.avatarBadgeOverhang,
                  bottom: -spec.avatarBadgeOverhang,
                  child: const _EditBadge(),
                ),
              ],
            ),
          )
        : disc;

    final content = ExcludeSemantics(child: visual);

    if (onPressed == null) {
      return Semantics(
        image: true,
        label: semanticLabel,
        value: busy ? busyLabel : null,
        liveRegion: busy,
        child: content,
      );
    }
    return SewlectPressable(
      onPressed: onPressed,
      outline: outline,
      label: semanticLabel,
      busy: busy,
      busyLabel: busyLabel,
      child: content,
    );
  }
}

class _EditBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final outline = RoundedRectOutline(theme.radii.pill);
    return CustomPaint(
      painter: OutlineShadowPainter(
        outline: outline,
        shadows: [theme.shadows.soft],
      ),
      child: CustomPaint(
        painter: OutlineSurfacePainter(
          outline: outline,
          color: theme.colors.white.withValues(alpha: spec.avatarBadgeOpacity),
          borderColor: theme.colors.white,
          borderWidth: theme.glass.borderWidth,
        ),
        foregroundPainter: Stitched.painter(
          context,
          outline: outline,
          compact: true,
          fine: true,
        ),
        child: SizedBox.square(
          dimension: spec.avatarBadgeSize,
          child: Center(
            child: SewlectIcon(
              SewlectIconName.cam,
              size: spec.avatarBadgeIconSize,
              color: theme.colors.azure,
            ),
          ),
        ),
      ),
    );
  }
}
