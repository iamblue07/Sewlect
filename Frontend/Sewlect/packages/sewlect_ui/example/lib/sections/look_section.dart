import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

class LookSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return GallerySection(
      title: 'The look',
      children: [
        GalleryItem(
          label: 'Glass header',
          child: GlassSurface(
            tier: GlassTier.floating,
            outline: BottomRoundedOutline(theme.radii.panel),
            padding: EdgeInsets.all(theme.spacing.s24),
            child: Text('Outfit', style: theme.text.titleSmall),
          ),
        ),
        const GalleryItem(
          label: 'Section header',
          child: SewlectSectionHeader(
            title: 'The pieces',
            trailing: '4 pieces',
          ),
        ),
        GalleryItem(
          label: 'Piece rows',
          child: Column(
            children: [
              PieceRow(
                image: SwatchImage(color: theme.colors.mist),
                fallbackIcon: SewlectIconName.top,
                overline: 'Top',
                title: 'Linen shirt',
                detail: 'Navy · Linen · Relaxed',
                price: 39,
                semanticLabel: 'Top, Linen shirt, €39',
                onPressed: () {},
              ),
              const StitchSeam(),
              PieceRow(
                image: null,
                fallbackIcon: SewlectIconName.bottom,
                overline: 'Bottom',
                title: 'Pleated trousers',
                detailLoading: true,
                price: 59,
                semanticLabel: 'Bottom, Pleated trousers, €59',
                onPressed: () {},
              ),
            ],
          ),
        ),
        const GalleryItem(
          label: 'Price tape',
          child: PriceTape(
            segments: [39, 59, 89],
            marker: PriceTapeMarker(value: 200, label: '€200'),
            startLabel: '€0',
            endLabel: '€187',
            semanticLabel: 'Price breakdown',
          ),
        ),
        GalleryItem(
          label: 'Fabric swatches',
          child: Wrap(
            spacing: theme.spacing.s12,
            runSpacing: theme.spacing.s8,
            children: [
              FabricSwatch(label: 'Navy', color: theme.swatches.navy),
              FabricSwatch(label: 'White', color: theme.swatches.white),
              const FabricSwatch(label: 'Multicolour'),
            ],
          ),
        ),
        GalleryItem(
          label: 'Spec row',
          child: SpecRow(
            label: 'Fabrics',
            value: Text('Linen, Cotton', style: theme.text.label),
          ),
        ),
      ],
    );
  }
}
