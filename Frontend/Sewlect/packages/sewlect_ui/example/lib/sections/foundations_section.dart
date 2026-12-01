import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FoundationsSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final colors = theme.colors;
    final gradients = theme.gradients;
    final shadows = theme.shadows;
    final text = theme.text;
    final spacing = theme.spacing;

    final styles = [
      ('Display', text.display),
      ('Headline', text.headline),
      ('Title', text.title),
      ('Title small', text.titleSmall),
      ('Body large', text.bodyLarge),
      ('Body', text.body),
      ('Body muted', text.bodyMuted),
      ('Label', text.label),
      ('Label strong', text.labelStrong),
      ('Button', text.button),
      ('Segment', text.segment),
      ('Caption', text.caption),
      ('Tape numerals', text.tapeNumerals),
    ];

    final swatches = [
      ('White', colors.white),
      ('Canvas', colors.canvas),
      ('Ice', colors.ice),
      ('Mist', colors.mist),
      ('Cyan light', colors.cyanLight),
      ('Azure', colors.azure),
      ('Deep blue', colors.deepBlue),
      ('Ink', colors.ink),
      ('Muted', colors.muted),
      ('Seam', colors.seam),
    ];

    final gradientList = [
      ('Action', gradients.action),
      ('Action soft', gradients.actionSoft),
      ('Acrylic', gradients.acrylic),
      ('Orb', gradients.orb),
      ('Progress', gradients.progress),
      ('Wordmark', gradients.wordmark),
      ('Mark stroke', gradients.markStroke),
      ('Mark tile', gradients.markTile),
    ];

    final shadowList = [
      ('Resting', shadows.resting),
      ('Floating', shadows.floating),
      ('Raised', shadows.raised),
      ('Soft', shadows.soft),
      ('Thumb', shadows.thumb),
      ('Action glow', shadows.actionGlow),
      ('Compact glow', shadows.compactGlow),
      ('Selected glow', shadows.selectedGlow),
      ('Acrylic', shadows.acrylic),
      ('Pin', shadows.pin),
      ('Tape', shadows.tape),
      ('Orb glow', shadows.orbGlow),
      ('Progress glow', shadows.progressGlow),
    ];

    Widget tile(String label, Decoration decoration) => SizedBox(
      width: spacing.s32 * 2,
      child: Column(
        children: [
          SizedBox(
            height: spacing.s32 + spacing.s12,
            width: double.infinity,
            child: DecoratedBox(decoration: decoration),
          ),
          SizedBox(height: spacing.s4),
          Text(label, style: text.caption, textAlign: TextAlign.center),
        ],
      ),
    );

    final radius = BorderRadius.circular(theme.radii.smallTile);

    return GallerySection(
      title: 'Foundations',
      children: [
        GalleryItem(
          label: 'Type scale',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (name, style) in styles) Text(name, style: style),
            ],
          ),
        ),
        GalleryItem(
          label: 'Colours',
          child: Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s12,
            children: [
              for (final (name, color) in swatches)
                tile(
                  name,
                  BoxDecoration(
                    color: color,
                    borderRadius: radius,
                    border: Border.all(color: colors.mist),
                  ),
                ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Gradients',
          child: Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s12,
            children: [
              for (final (name, gradient) in gradientList)
                tile(
                  name,
                  BoxDecoration(gradient: gradient, borderRadius: radius),
                ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Shadows',
          child: Wrap(
            spacing: spacing.s12,
            runSpacing: spacing.s16,
            children: [
              for (final (name, shadow) in shadowList)
                tile(
                  name,
                  BoxDecoration(
                    color: colors.white,
                    borderRadius: radius,
                    boxShadow: [shadow],
                  ),
                ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Icons',
          child: Wrap(
            spacing: spacing.s16,
            runSpacing: spacing.s16,
            children: [
              for (final name in SewlectIconName.values) ...[
                SewlectIcon(name),
                if (name.hasFilled) SewlectIcon(name, filled: true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
