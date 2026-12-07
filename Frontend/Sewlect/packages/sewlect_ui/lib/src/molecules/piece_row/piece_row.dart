import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/chip/sewlect_chip.dart';
import 'package:sewlect_ui/src/atoms/price/sewlect_price.dart';
import 'package:sewlect_ui/src/atoms/skeleton/sewlect_skeleton.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/interaction/sewlect_pressable.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_fit.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_size.dart';

class PieceRow extends StatelessWidget {
  const new({
    required this.image,
    required this.fallbackIcon,
    required this.overline,
    required this.title,
    required this.price,
    required this.onPressed,
    required this.semanticLabel,
    this.detail,
    this.detailLoading = false,
    this.unavailableLabel,
    super.key,
  });

  final ImageProvider? image;
  final SewlectIconName fallbackIcon;
  final String overline;
  final String title;
  final String? detail;
  final bool detailLoading;

  /// Set when the product has left the catalog; shown as a chip.
  final String? unavailableLabel;
  final num price;
  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.look;
    final spacing = theme.spacing;
    final detail = this.detail;
    final unavailable = unavailableLabel;

    return SewlectPressable(
      onPressed: onPressed,
      outline: RoundedRectOutline(theme.radii.smallTile),
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: spec.pieceRowVerticalPadding),
          child: Row(
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colors.mist,
                    width: spec.pieceRowPhotoBorderWidth,
                  ),
                  borderRadius: BorderRadius.circular(theme.radii.smallTile),
                ),
                child: SizedBox(
                  width: spec.pieceRowPhotoWidth,
                  height: spec.pieceRowPhotoHeight,
                  child: ProductPhoto(
                    image: image,
                    fit: ProductPhotoFit.contain,
                    size: ProductPhotoSize.smallTile,
                    fallbackIcon: fallbackIcon,
                  ),
                ),
              ),
              SizedBox(width: spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      overline,
                      style: theme.text.caption.copyWith(
                        color: theme.colors.muted,
                      ),
                    ),
                    Text(
                      title,
                      style: theme.text.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detailLoading) ...[
                      SizedBox(height: spacing.s4),
                      SewlectSkeleton.text(style: theme.text.label),
                    ] else if (detail != null)
                      Text(
                        detail,
                        style: theme.text.labelMuted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (unavailable != null) ...[
                      SizedBox(height: spacing.s4),
                      SewlectChip.display(label: unavailable),
                    ],
                  ],
                ),
              ),
              SizedBox(width: spacing.s12),
              SewlectPrice(price),
            ],
          ),
        ),
      ),
    );
  }
}
