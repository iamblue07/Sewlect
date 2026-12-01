import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class BrandSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return GallerySection(
      title: 'Brand',
      children: [
        GalleryItem(
          label: 'Mark: light, on gradient, deep',
          child: Wrap(
            spacing: spacing.s16,
            runSpacing: spacing.s16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final variant in SewlectMarkVariant.values) ...[
                SewlectMark(size: spacing.s32 * 2, variant: variant),
                SewlectMark(size: theme.brand.markMinSize, variant: variant),
              ],
            ],
          ),
        ),
        const GalleryItem(label: 'Wordmark', child: SewlectWordmark()),
      ],
    );
  }
}
