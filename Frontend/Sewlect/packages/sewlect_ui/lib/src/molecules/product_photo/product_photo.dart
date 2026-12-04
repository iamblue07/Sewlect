import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/outline_clipper.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_fit.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_size.dart';

class ProductPhoto extends StatelessWidget {
  const new({
    required this.image,
    required this.fit,
    required this.fallbackIcon,
    this.fallbackLabel,
    this.size = ProductPhotoSize.tile,
    super.key,
  });

  final ImageProvider? image;
  final ProductPhotoFit fit;
  final SewlectIconName fallbackIcon;
  final String? fallbackLabel;
  final ProductPhotoSize size;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final outline = RoundedRectOutline(switch (size) {
      ProductPhotoSize.tile => theme.radii.tile,
      ProductPhotoSize.smallTile => theme.radii.smallTile,
    });
    final fallback = _Fallback(icon: fallbackIcon, label: fallbackLabel);
    final image = this.image;
    final covering = fit == ProductPhotoFit.cover;

    return ExcludeSemantics(
      child: ClipPath(
        clipper: OutlineClipper(outline),
        child: ColoredBox(
          color: theme.colors.white,
          child: SizedBox.expand(
            child: image == null
                ? fallback
                : Image(
                    image: image,
                    fit: covering ? BoxFit.cover : BoxFit.contain,
                    alignment: covering
                        ? Alignment.topCenter
                        : Alignment.center,
                    frameBuilder: (context, child, frame, synchronous) =>
                        synchronous || frame != null
                        ? child
                        : const SewlectSkeleton.box(
                            height: double.infinity,
                            radius: 0,
                          ),
                    errorBuilder: (context, error, stackTrace) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const new({required this.icon, required this.label});

  final SewlectIconName icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final padding = theme.spacing.s8;
    final label = this.label;
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: math.max(0, constraints.maxWidth - padding * 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SewlectIcon(icon, color: theme.colors.muted),
                  if (label != null) ...[
                    SizedBox(height: theme.spacing.s8),
                    Text(
                      label,
                      style: theme.text.labelMuted,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
