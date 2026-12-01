import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class MaterialsSection extends StatefulWidget {
  const new({super.key});

  @override
  State<MaterialsSection> createState() => _MaterialsSectionState();
}

class _MaterialsSectionState extends State<MaterialsSection> {
  double _stitchProgress = 1;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final colors = theme.colors;
    final spacing = theme.spacing;
    final radii = theme.radii;
    final panelHeight = spacing.s32 * 3;

    Widget stripes() => Column(
      children: [
        for (var row = 0; row < 5; row++)
          Expanded(
            child: ColoredBox(
              color: row.isEven ? colors.azure : colors.canvas,
              child: Center(
                child: Text('Look 0427 · €119', style: theme.text.titleSmall),
              ),
            ),
          ),
      ],
    );

    return GallerySection(
      title: 'Materials',
      children: [
        GalleryItem(
          label: 'Glass: floating (blurs) over resting',
          child: SizedBox(
            height: panelHeight * 2,
            child: Stack(
              children: [
                Positioned.fill(child: stripes()),
                Positioned(
                  left: spacing.s16,
                  right: spacing.s16,
                  top: spacing.s16,
                  height: panelHeight - spacing.s24,
                  child: GlassSurface(
                    tier: GlassTier.floating,
                    radius: radii.panel,
                    child: Center(
                      child: Text('Floating', style: theme.text.title),
                    ),
                  ),
                ),
                Positioned(
                  left: spacing.s16,
                  right: spacing.s16,
                  bottom: spacing.s16,
                  height: panelHeight - spacing.s24,
                  child: GlassSurface(
                    child: Center(
                      child: Text('Resting', style: theme.text.title),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          label: 'Stitch (drag to sew in)',
          child: Column(
            children: [
              SizedBox(
                height: panelHeight,
                child: Stitched(
                  radius: radii.tile,
                  progress: _stitchProgress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.white,
                      borderRadius: BorderRadius.circular(radii.tile),
                    ),
                  ),
                ),
              ),
              Slider(
                value: _stitchProgress,
                onChanged: (value) => setState(() => _stitchProgress = value),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Measuring tape',
          child: SizedBox(
            height: panelHeight * 1.5,
            child: Row(
              children: [
                const MeasuringTape(
                  axis: Axis.vertical,
                  startLabel: '182 cm',
                  endLabel: '0',
                ),
                SizedBox(width: spacing.s16),
                const Expanded(
                  child: Column(
                    children: [
                      MeasuringTape(
                        startLabel: 'Look 0427',
                        endLabel: '4 pieces',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          label: 'Thread, pin and spine',
          child: SizedBox(
            height: panelHeight * 1.5,
            child: Stack(
              children: [
                Thread(
                  from: Offset(spacing.s32 * 3, panelHeight * 1.3),
                  to: Offset(spacing.s32 * 5, spacing.s20),
                ),
                Positioned(
                  left: spacing.s32 * 5 - theme.pin.headSize / 2,
                  top: spacing.s20 - theme.pin.headSize / 2,
                  child: const Pin(),
                ),
                Thread(
                  from: Offset(spacing.s32 * 8, spacing.s16),
                  to: Offset(spacing.s32 * 8, panelHeight * 1.4),
                  style: ThreadStyle.spine,
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          label: 'Acrylic and AI orb',
          child: Row(
            children: [
              SizedBox(
                width: spacing.s32 * 4,
                height: spacing.s32 * 3,
                child: AcrylicSurface(
                  outline: RoundedRectOutline(radii.chip),
                  child: const Center(
                    child: SewlectPrice(
                      119,
                      size: SewlectPriceSize.large,
                      tone: SewlectPriceTone.onGradient,
                    ),
                  ),
                ),
              ),
              SizedBox(width: spacing.s24),
              AiOrb(size: spacing.s32 + spacing.s4),
              SizedBox(width: spacing.s16),
              const GlassNavOrbIcon(),
            ],
          ),
        ),
      ],
    );
  }
}
