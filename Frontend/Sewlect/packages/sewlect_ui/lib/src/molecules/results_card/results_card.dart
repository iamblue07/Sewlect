import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button.dart';
import 'package:sewlect_ui/src/atoms/button/sewlect_button_size.dart';
import 'package:sewlect_ui/src/foundations/icons/sewlect_icon_name.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_theme.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/orb/shimmering_orb.dart';
import 'package:sewlect_ui/src/materials/outline/rounded_rect_outline.dart';
import 'package:sewlect_ui/src/materials/stitch/running_stitch.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_fit.dart';
import 'package:sewlect_ui/src/molecules/product_photo/product_photo_size.dart';

enum _ResultsKind { searching, done, message }

class ResultsCard extends StatelessWidget {
  const new searching({required this.message, this.showOrb = true, super.key})
    : _kind = _ResultsKind.searching,
      images = const [],
      actionLabel = null,
      onAction = null;

  const new done({
    required this.message,
    required this.images,
    required String this.actionLabel,
    required this.onAction,
    super.key,
  }) : _kind = _ResultsKind.done,
       showOrb = false;

  const new message({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : _kind = _ResultsKind.message,
       images = const [],
       showOrb = false;

  final String message;
  final List<ImageProvider?> images;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showOrb;
  final _ResultsKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;
    final actionLabel = this.actionLabel;

    final content = switch (_kind) {
      _ResultsKind.searching => Row(
        children: [
          if (showOrb) ...[
            ShimmeringOrb(size: spec.resultsOrbSize, shimmering: true),
            SizedBox(width: spec.resultsGap),
          ],
          Expanded(child: Text(message, style: theme.text.body)),
        ],
      ),
      _ResultsKind.done => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: theme.text.titleSmall),
          SizedBox(height: spec.resultsGap),
          _strip(theme),
          SizedBox(height: spec.resultsGap),
          if (actionLabel != null)
            SewlectButton.primary(
              label: actionLabel,
              onPressed: onAction,
              size: SewlectButtonSize.compact,
              expand: true,
            ),
        ],
      ),
      _ResultsKind.message => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: theme.text.body),
          if (actionLabel != null) ...[
            SizedBox(height: spec.resultsGap),
            SewlectButton.secondary(
              label: actionLabel,
              onPressed: onAction,
              size: SewlectButtonSize.compact,
            ),
          ],
        ],
      ),
    };

    final card = GlassSurface(
      radius: theme.radii.panel,
      stitched: _kind != _ResultsKind.searching,
      padding: EdgeInsets.all(spec.resultsPadding),
      child: SizedBox(width: double.infinity, child: content),
    );

    if (_kind != _ResultsKind.searching) {
      return card;
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: RunningStitch(
        outline: RoundedRectOutline(theme.radii.panel),
        inset: theme.stitch.inset,
        color: theme.colors.azure,
        strokeWidth: theme.stitch.width,
        running: true,
        child: card,
      ),
    );
  }

  Widget _strip(SewlectTheme theme) {
    final spec = theme.stylist;
    return SizedBox(
      height: spec.resultsPhotoHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < spec.resultsPhotoCount; index++) ...[
            if (index > 0) SizedBox(width: theme.spacing.s8),
            Expanded(
              child: index < images.length
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.white,
                        borderRadius: BorderRadius.circular(
                          theme.radii.smallTile,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(spec.resultsPhotoPadding),
                        child: ProductPhoto(
                          image: images[index],
                          fit: ProductPhotoFit.contain,
                          fallbackIcon: SewlectIconName.hanger,
                          size: ProductPhotoSize.smallTile,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}
