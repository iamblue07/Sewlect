import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/molecules/framed_image/framed_image.dart';

class SewlectPhotoSlot extends StatelessWidget {
  const new({
    required this.title,
    required this.caption,
    required this.semanticLabel,
    required this.onPressed,
    this.image,
    this.busy = false,
    this.busyLabel,
    this.onImageError,
    super.key,
  });

  final String title;
  final String caption;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final ImageProvider? image;
  final bool busy;
  final String? busyLabel;
  final VoidCallback? onImageError;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final colors = theme.colors;
    final radius = theme.radii.tile;
    final outline = RoundedRectOutline(radius);
    final image = this.image;

    final frame = RunningStitch(
      outline: outline,
      inset: spec.photoStitchInset,
      strokeWidth: theme.stitch.fineWidth,
      color: image == null ? colors.seam : colors.azure,
      running: busy,
      visible: image == null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.white.withValues(
            alpha: image == null ? theme.glass.restingFillOpacity : 1,
          ),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: image == null ? null : [theme.shadows.soft],
        ),
        child: AspectRatio(
          aspectRatio: spec.photoAspectRatio,
          child: Padding(
            padding: EdgeInsets.all(spec.photoFramePadding),
            child: image == null
                ? Center(
                    child: SewlectIcon(
                      SewlectIconName.plus,
                      size: spec.photoAddIconSize,
                      color: colors.azure,
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(theme.radii.smallTile),
                    child: FramedImage(
                      image: image,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      onError: onImageError,
                    ),
                  ),
          ),
        ),
      ),
    );

    return SewlectPressable(
      onPressed: onPressed,
      outline: outline,
      label: semanticLabel,
      busy: busy,
      busyLabel: busyLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          frame,
          SizedBox(height: spec.photoCaptionGap),
          Text(
            title,
            style: theme.text.labelStrong,
            textAlign: TextAlign.center,
          ),
          Text(
            caption,
            style: theme.text.labelMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
