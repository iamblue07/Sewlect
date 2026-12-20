import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_colour.dart';
import 'package:sewlect/features/outfit/domain/models/look_summary.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_look.dart';
import 'package:sewlect/features/outfit/presentation/widgets/garment_colour_presentation.dart';
import 'package:sewlect/features/outfit/presentation/widgets/look_panel.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class LookSection extends StatelessWidget {
  const new({required this.look, required this.preferredStyles, super.key});

  static const _skeletonRows = 3;

  final OutfitLook look;
  final Set<String> preferredStyles;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    if (!look.loading && (look.failed || look.summary.isEmpty)) {
      return const SizedBox.shrink();
    }
    final rows = look.loading
        ? [
            for (var row = 0; row < _skeletonRows; row++)
              SewlectSkeleton.text(style: theme.text.body),
          ]
        : _rows(context, look.summary);

    return LookPanel(
      title: l10n.lookTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) ...[
              SizedBox(height: theme.spacing.s12),
              const StitchSeam(),
              SizedBox(height: theme.spacing.s12),
            ],
            row,
          ],
        ],
      ),
    );
  }

  List<Widget> _rows(BuildContext context, LookSummary summary) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;

    Widget text(String label, String value) => SpecRow(
      label: label,
      value: Text(value, style: theme.text.label),
    );

    return [
      if (summary.palette.isNotEmpty)
        SpecRow(
          label: l10n.lookPalette,
          value: Wrap(
            spacing: spacing.s12,
            runSpacing: spacing.s8,
            children: [
              for (final name in summary.palette)
                FabricSwatch(
                  label: name,
                  color: GarmentColour.of(name)?.shade(theme.swatches),
                ),
            ],
          ),
        ),
      if (summary.fabrics.isNotEmpty)
        text(l10n.lookFabrics, summary.fabrics.join(', ')),
      if (summary.occasions.isNotEmpty)
        text(l10n.lookWearItFor, joinParts(l10n, summary.occasions)),
      if (summary.seasons.isNotEmpty)
        text(l10n.lookSeason, joinParts(l10n, summary.seasons)),
      if (summary.dressCode case final dressCode?)
        text(l10n.lookDressCode, dressCode),
      if (summary.styleTags.isNotEmpty)
        SpecRow(
          label: l10n.lookStyle,
          value: Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s8,
            children: [
              for (final tag in summary.styleTags) _chip(context, tag),
            ],
          ),
        ),
    ];
  }

  Widget _chip(BuildContext context, String tag) {
    final selected = preferredStyles.contains(tag.toLowerCase());
    final chip = SewlectChip.display(label: tag, selected: selected);
    if (!selected) {
      return chip;
    }
    return Semantics(
      label: '$tag, ${context.l10n.lookMatchesStyles}',
      excludeSemantics: true,
      child: chip,
    );
  }
}
