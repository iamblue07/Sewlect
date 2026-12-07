import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The live models on the Overview, with a line for a shadow being filled.
class ModelsSummaryCard extends StatelessWidget {
  const new({required this.models, required this.onOpen, super.key});

  final AdminModels models;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final shadow = models.shadow;

    return SewlectSectionCard(
      title: l10n.adminModelsHeading,
      trailing: SewlectButton.text(
        label: l10n.adminOpenModels,
        size: SewlectButtonSize.compact,
        onPressed: onOpen,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final role in [
            ModelRole.chat,
            ModelRole.classifier,
            ModelRole.embedding,
          ])
            if (models.roleOf(role) case final choice?)
              SewlectListRow(
                label: l10n.modelRoleLabel(role),
                value: choice.activeModel,
                trailing: SewlectListRowTrailing.none,
              ),
          if (shadow.exists) ...[
            SizedBox(height: spacing.s8),
            Text(
              l10n.adminShadowLine(
                shadow.model!,
                format.format(shadow.filled),
                format.format(shadow.total),
              ),
              style: theme.text.labelMuted,
            ),
          ],
        ],
      ),
    );
  }
}
