import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class BrandSection extends StatelessWidget {
  const new({super.key});

  static const _sizes = [20.0, 32.0, 64.0, 128.0];

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return GallerySection(
      title: 'Brand',
      children: [
        for (final variant in SewlectMarkVariant.values)
          GalleryItem(
            label: 'Mark, ${variant.name}: 20, 32, 64 and 128 px',
            child: Wrap(
              spacing: spacing.s16,
              runSpacing: spacing.s16,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                for (final size in _sizes)
                  SewlectMark(size: size, variant: variant),
              ],
            ),
          ),
        GalleryItem(
          label: 'Mark, one colour',
          child: Wrap(
            spacing: spacing.s16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final size in _sizes)
                SewlectMark.monochrome(
                  size: size,
                  color: theme.colors.deepBlue,
                ),
            ],
          ),
        ),
        const GalleryItem(
          label: 'Mark at 1024 px (scroll sideways)',
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SewlectMark(size: 1024),
          ),
        ),
        const GalleryItem(label: 'Wordmark', child: SewlectWordmark()),
      ],
    );
  }
}
