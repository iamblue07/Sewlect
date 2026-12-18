import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_models_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// One model setting, as a quiet row. With a single allowed model, or one the
/// server keeps to itself, it is read only.
class ModelSetting extends ConsumerWidget {
  const new({required this.choice, this.readOnly = false, super.key});

  final ModelChoice choice;

  /// The model is picked elsewhere; this section only shows it.
  final bool readOnly;

  Future<void> _switch(
    BuildContext context,
    AdminModelsController controller,
    String model,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminModelSwitchTitle(l10n.modelRoleLabel(choice.role)),
      body: l10n.adminModelSwitchBody(model),
      confirmLabel: l10n.adminModelSwitch,
    );
    if (confirmed) {
      await controller.select(choice.role, model);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final busy = ref.watch(adminModelsControllerProvider);
    final label = l10n.modelRoleLabel(choice.role);

    if (readOnly || !choice.selectable || choice.allowedModels.length <= 1) {
      return SewlectListRow(
        label: label,
        value: choice.activeModel,
        trailing: SewlectListRowTrailing.none,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.text.labelStrongMuted),
        SizedBox(height: spacing.s8),
        Wrap(
          spacing: spacing.s8,
          runSpacing: spacing.s8,
          children: [
            for (final model in choice.allowedModels)
              SewlectChip.selectable(
                label: model,
                selected: model == choice.activeModel,
                // The live one stays enabled so that it doesn't look faded.
                onChanged: busy
                    ? null
                    : (_) {
                        if (model != choice.activeModel) {
                          unawaited(
                            _switch(
                              context,
                              ref.read(adminModelsControllerProvider.notifier),
                              model,
                            ),
                          );
                        }
                      },
              ),
          ],
        ),
      ],
    );
  }
}
