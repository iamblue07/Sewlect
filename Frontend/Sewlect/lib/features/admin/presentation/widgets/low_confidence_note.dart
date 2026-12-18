import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/bulk_confidence_scale.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The red note under the bulk apply count when the minimum confidence is low.
/// Nothing is blocked; it only says to look first. Shows nothing at 70% and up.
class LowConfidenceNote extends StatelessWidget {
  const new({required this.index, super.key});

  /// The slider's index, which is the percent.
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final warns = BulkConfidenceScale.warnsAt(index);
    return Semantics(
      liveRegion: true,
      child: warns
          ? Padding(
              padding: EdgeInsets.only(top: theme.spacing.s8),
              child: Text(
                context.l10n.adminBulkLowConfidenceNote,
                style: theme.text.label.copyWith(color: theme.colors.error),
                textAlign: TextAlign.center,
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
