import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/molecules/framed_image/framed_image.dart';

class SewlectImageTile extends StatelessWidget {
  const new({
    required ImageProvider this.image,
    required String this.caption,
    required String this.semanticLabel,
    required this.onPressed,
    this.onImageError,
    super.key,
  });

  const new skeleton({super.key})
    : image = null,
      caption = null,
      semanticLabel = null,
      onPressed = null,
      onImageError = null;

  final ImageProvider? image;
  final String? caption;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final VoidCallback? onImageError;

  static double heightFor(BuildContext context, double width) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final inherited = DefaultTextStyle.of(context);
    final line = TextPainter(
      text: TextSpan(
        text: ' ',
        style: inherited.style.merge(theme.text.labelMuted),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: inherited.textHeightBehavior,
    )..layout();
    final captionHeight = line.height;
    line.dispose();
    return width / spec.imageTileAspectRatio +
        spec.imageTileCaptionGap +
        captionHeight.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.profile;
    final radius = theme.radii.tile;
    final image = this.image;
    final caption = this.caption;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: spec.imageTileAspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.white,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [theme.shadows.soft],
            ),
            child: Padding(
              padding: EdgeInsets.all(spec.imageTileFramePadding),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  radius - spec.imageTileFramePadding,
                ),
                child: image == null
                    ? const SewlectSkeleton.box(
                        height: double.infinity,
                        radius: 0,
                      )
                    : FramedImage(
                        image: image,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        onError: onImageError,
                      ),
              ),
            ),
          ),
        ),
        if (caption != null) ...[
          SizedBox(height: spec.imageTileCaptionGap),
          Text(
            caption,
            style: theme.text.labelMuted,
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ],
      ],
    );

    if (image == null) {
      return ExcludeSemantics(child: content);
    }
    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(radius),
      label: semanticLabel,
      child: ExcludeSemantics(child: content),
    );
  }
}
