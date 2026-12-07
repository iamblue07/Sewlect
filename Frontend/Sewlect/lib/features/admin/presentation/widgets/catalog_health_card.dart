import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The catalog on one measuring tape: embedded, missing and retired, then the
/// open audit flags and the way into reviewing them.
class CatalogHealthCard extends StatelessWidget {
  const new({required this.catalog, required this.onReview, super.key});

  final CatalogHealth catalog;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final flagged = catalog.flagged;

    return SewlectSectionCard(
      title: l10n.adminCatalogHeading,
      subtitle: l10n.adminCatalogProducts(format.format(catalog.products)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.adminCatalogTapeLabel,
            child: ExcludeSemantics(child: CatalogTape(catalog: catalog)),
          ),
          SizedBox(height: spacing.s12),
          Wrap(
            spacing: spacing.s16,
            runSpacing: spacing.s8,
            children: [
              _Count(
                color: theme.colors.azure,
                label: l10n.adminTapeEmbedded,
                value: format.format(catalog.embedded),
              ),
              _Count(
                color: theme.colors.deepBlue,
                label: l10n.adminTapeMissing,
                value: format.format(catalog.missingEmbedding),
              ),
              _Count(
                color: theme.colors.muted,
                label: l10n.adminTapeRetired,
                value: format.format(catalog.retired),
              ),
            ],
          ),
          SizedBox(height: spacing.s16),
          Text(l10n.adminAuditFlags, style: theme.text.labelStrongMuted),
          SizedBox(height: spacing.s8),
          if (flagged == 0)
            Text(l10n.adminNoFlags, style: theme.text.bodyMuted)
          else
            Wrap(
              spacing: spacing.s8,
              runSpacing: spacing.s8,
              children: [
                for (final verdict in [
                  AuditVerdict.retire,
                  AuditVerdict.fix,
                  AuditVerdict.review,
                ])
                  SewlectChip.display(
                    label: l10n.adminVerdictCount(
                      l10n.verdictLabel(verdict),
                      catalog.openOf(verdict),
                    ),
                  ),
              ],
            ),
          if (flagged > 0) ...[
            SizedBox(height: spacing.s12),
            SewlectButton.primary(
              label: l10n.adminReviewFlagged(flagged),
              expand: true,
              onPressed: onReview,
            ),
          ],
        ],
      ),
    );
  }
}

/// A measuring tape split in proportion to what is embedded, missing and
/// retired.
class CatalogTape extends StatelessWidget {
  const new({required this.catalog, super.key});

  final CatalogHealth catalog;

  /// A part with anything in it is at least this wide, so a few hundred
  /// products out of tens of thousands can still be seen.
  static const double minPartWidth = 6;

  /// The parts' widths along [width]: in proportion to their counts, except
  /// that no counted part goes under [minPartWidth].
  static List<double> widthsFor(List<int> counts, double width) {
    final widths = List<double>.filled(counts.length, 0);
    final open = {
      for (var i = 0; i < counts.length; i++)
        if (counts[i] > 0) i,
    };
    var room = width;
    var again = true;
    while (again && open.isNotEmpty) {
      again = false;
      final total = open.fold(0, (sum, i) => sum + counts[i]);
      for (final i in open.toList()) {
        if (room * counts[i] / total < minPartWidth) {
          widths[i] = minPartWidth;
          open.remove(i);
          room -= minPartWidth;
          again = true;
          break;
        }
      }
    }
    final total = open.fold(0, (sum, i) => sum + counts[i]);
    for (final i in open) {
      widths[i] = room * counts[i] / total;
    }
    return widths;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final colors = theme.colors;
    final counts = [
      catalog.embedded,
      catalog.missingEmbedding,
      catalog.retired,
    ];
    // Light enough for the ticks painted over them to read.
    final shades = [
      colors.azure.withValues(alpha: 0.45),
      colors.deepBlue.withValues(alpha: 0.65),
      colors.muted.withValues(alpha: 0.55),
    ];

    return SizedBox(
      height: theme.tape.thickness,
      child: MeasuringTape(
        fill: LayoutBuilder(
          builder: (context, constraints) {
            final widths = widthsFor(counts, constraints.maxWidth);
            return Row(
              // Without this the colours have no height and nothing shows.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widths.length; i++)
                  if (widths[i] > 0)
                    SizedBox(
                      key: ValueKey('catalog-part-$i'),
                      width: widths[i],
                      child: ColoredBox(color: shades[i]),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const new({required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        SizedBox(width: theme.spacing.s4),
        Text(value, style: theme.text.tapeValue),
        SizedBox(width: theme.spacing.s4),
        Text(label, style: theme.text.labelMuted),
      ],
    );
  }
}
