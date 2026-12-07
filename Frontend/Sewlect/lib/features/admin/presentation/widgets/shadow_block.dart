import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_models_controller.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The embedding model being swapped in: its fill, and activating, rolling
/// back or discarding it.
class ShadowBlock extends ConsumerWidget {
  const new({
    required this.shadow,
    required this.embeddingJobRunning,
    required this.onFill,
    super.key,
  });

  final EmbeddingShadow shadow;

  /// The server refuses a swap while a job writes embeddings.
  final bool embeddingJobRunning;

  /// Null when a new model can't be filled right now.
  final VoidCallback? onFill;

  Future<void> _activate(
    BuildContext context,
    AdminModelsController controller,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminShadowActivateTitle(shadow.model ?? ''),
      body: l10n.adminShadowActivateBody,
      confirmLabel: l10n.adminShadowActivate,
    );
    if (confirmed) {
      await controller.activate();
    }
  }

  Future<void> _rollBack(
    BuildContext context,
    AdminModelsController controller,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminShadowRollBackTitle,
      body: l10n.adminShadowRollBackBody,
      confirmLabel: l10n.adminShadowRollBack,
    );
    if (confirmed) {
      await controller.rollBack();
    }
  }

  Future<void> _discard(
    BuildContext context,
    AdminModelsController controller,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminShadowDiscardTitle,
      body: l10n.adminShadowDiscardBody,
      confirmLabel: l10n.adminShadowDiscard,
      danger: true,
    );
    if (confirmed) {
      await controller.discard();
    }
  }

  /// The first thing standing in the way of the swap button, in words. Nothing
  /// when the button is enabled.
  List<Widget> _blocked(
    BuildContext context, {
    required String needsFill,
    required String needsIndex,
    required String needsJob,
  }) {
    final theme = context.sewlect;
    final reason = shadow.filled < shadow.total
        ? needsFill
        : !shadow.indexReady || !shadow.complete
        ? needsIndex
        : embeddingJobRunning
        ? needsJob
        : null;
    return [
      if (reason != null) ...[
        SizedBox(height: theme.spacing.s4),
        Text(reason, style: theme.text.labelMuted, textAlign: TextAlign.center),
      ],
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final busy = ref.watch(adminModelsControllerProvider);
    final controller = ref.read(adminModelsControllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminShadowHeading, style: theme.text.labelStrongMuted),
        SizedBox(height: spacing.s8),
        if (!shadow.exists)
          Text(l10n.adminShadowNone, style: theme.text.bodyMuted)
        else ...[
          Text(shadow.model!, style: theme.text.body),
          SizedBox(height: spacing.s8),
          TapeProgress(
            value: shadow.progress,
            caption: l10n.adminShadowFill(
              format.format(shadow.filled),
              format.format(shadow.total),
            ),
            semanticLabel: l10n.adminShadowHeading,
          ),
          SizedBox(height: spacing.s8),
          Text(
            shadow.previousActive
                ? l10n.adminShadowPrevious
                : shadow.indexReady
                ? l10n.adminShadowIndexReady
                : l10n.adminShadowIndexBuilding,
            style: theme.text.labelMuted,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: spacing.s12),
          if (!shadow.previousActive) ...[
            // The section's main button only once the swap can be made.
            (shadow.canActivate && !embeddingJobRunning
                ? SewlectButton.primary
                : SewlectButton.secondary)(
              label: l10n.adminShadowActivate,
              hapticAction: SewlectHapticAction.apply,
              busy: busy,
              busyLabel: l10n.adminWorking,
              expand: true,
              onPressed: busy || !shadow.canActivate || embeddingJobRunning
                  ? null
                  : () => unawaited(_activate(context, controller)),
            ),
            ..._blocked(
              context,
              needsFill: l10n.adminShadowActivateNeedsFill(
                format.format(shadow.total),
              ),
              needsIndex: l10n.adminShadowActivateNeedsIndex,
              needsJob: l10n.adminShadowActivateNeedsJob,
            ),
          ] else ...[
            SewlectButton.secondary(
              label: l10n.adminShadowRollBack,
              hapticAction: SewlectHapticAction.apply,
              busy: busy,
              busyLabel: l10n.adminWorking,
              expand: true,
              onPressed: busy || !shadow.canRollBack || embeddingJobRunning
                  ? null
                  : () => unawaited(_rollBack(context, controller)),
            ),
            ..._blocked(
              context,
              needsFill: l10n.adminShadowRollBackNeedsFill(
                format.format(shadow.total),
              ),
              needsIndex: l10n.adminShadowRollBackNeedsIndex,
              needsJob: l10n.adminShadowRollBackNeedsJob,
            ),
          ],
          SizedBox(height: spacing.s8),
          SewlectButton.text(
            label: l10n.adminShadowDiscard,
            expand: true,
            onPressed: busy
                ? null
                : () => unawaited(_discard(context, controller)),
          ),
        ],
        SizedBox(height: spacing.s8),
        SewlectButton.secondary(
          label: l10n.adminShadowFillNew,
          expand: true,
          onPressed: busy ? null : onFill,
        ),
      ],
    );
  }
}
