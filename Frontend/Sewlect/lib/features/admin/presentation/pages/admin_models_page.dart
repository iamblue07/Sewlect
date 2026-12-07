import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_models_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/admin_models_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/start_job_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AdminModelsPage extends ConsumerWidget {
  const new({required this.onBack, required this.onOpenJob, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenJob;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.sewlect.spacing;
    final models = ref.watch(adminModelsControllerProvider);
    final controller = ref.read(adminModelsControllerProvider.notifier);

    return AdminScaffold(
      title: l10n.adminModelsTitle,
      onBack: onBack,
      child: switch (models) {
        AsyncValue(:final value?) => AdminScroll(
          onRefresh: controller.refresh,
          children: _cards(context, value, controller),
        ),
        AsyncValue(:final error?) => Center(
          child: Padding(
            padding: EdgeInsets.all(spacing.screenGutter),
            child: FailureErrorState(
              error: error,
              retrying: models.isLoading,
              onRetry: () => ref.invalidate(adminModelsControllerProvider),
            ),
          ),
        ),
        _ => Center(
          child: Padding(
            padding: EdgeInsets.all(spacing.screenGutter),
            child: SewlectProgressBar(
              value: null,
              semanticLabel: l10n.adminLoading,
            ),
          ),
        ),
      },
    );
  }

  List<Widget> _cards(
    BuildContext context,
    AdminModelsState state,
    AdminModelsController controller,
  ) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final models = state.models;
    return [
      for (final role in [ModelRole.chat, ModelRole.classifier])
        if (models.roleOf(role) case final choice?)
          SewlectSectionCard(
            title: l10n.modelRoleLabel(role),
            subtitle: choice.activeModel,
            child: Wrap(
              spacing: theme.spacing.s8,
              runSpacing: theme.spacing.s8,
              children: [
                for (final model in choice.allowedModels)
                  SewlectChip.selectable(
                    label: model,
                    selected: model == choice.activeModel,
                    onChanged: state.busy || model == choice.activeModel
                        ? null
                        : (_) => unawaited(
                            _switch(context, controller, role, model),
                          ),
                  ),
              ],
            ),
          ),
      _EmbeddingCard(
        models: models,
        busy: state.busy,
        embeddingJobRunning: state.embeddingJobRunning,
        onActivate: () => unawaited(_activate(context, controller, models)),
        onRollBack: () => unawaited(_rollBack(context, controller)),
        onDiscard: () => unawaited(_discard(context, controller)),
        onFill: () => unawaited(_fill(context, models)),
      ),
      SewlectSectionCard(
        title: l10n.adminModelsGuard,
        subtitle: models.guardModel,
        child: Text(l10n.adminModelsServerSet, style: theme.text.labelMuted),
      ),
    ];
  }

  Future<void> _switch(
    BuildContext context,
    AdminModelsController controller,
    ModelRole role,
    String model,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminModelSwitchTitle(l10n.modelRoleLabel(role)),
      body: l10n.adminModelSwitchBody(model),
      confirmLabel: l10n.adminModelSwitch,
    );
    if (confirmed) {
      await controller.select(role, model);
    }
  }

  Future<void> _activate(
    BuildContext context,
    AdminModelsController controller,
    AdminModels models,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: l10n.adminShadowActivateTitle(models.shadow.model ?? ''),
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

  Future<void> _fill(BuildContext context, AdminModels models) async {
    final embedding = models.roleOf(ModelRole.embedding);
    final other = embedding?.allowedModels.firstWhere(
      (model) => model != embedding.activeModel,
      orElse: () => embedding.activeModel,
    );
    final id = await showStartJobSheet(
      context,
      kind: AdminJobKind.reembedAll,
      model: other,
    );
    if (id != null && context.mounted) {
      onOpenJob(id);
    }
  }
}

class _EmbeddingCard extends StatelessWidget {
  const new({
    required this.models,
    required this.busy,
    required this.embeddingJobRunning,
    required this.onActivate,
    required this.onRollBack,
    required this.onDiscard,
    required this.onFill,
  });

  final AdminModels models;
  final bool busy;
  final bool embeddingJobRunning;
  final VoidCallback onActivate;
  final VoidCallback onRollBack;
  final VoidCallback onDiscard;
  final VoidCallback onFill;

  /// The first thing standing in the way of the swap button, in words. Nothing
  /// when the button is enabled.
  List<Widget> _blocked(
    BuildContext context, {
    required String needsFill,
    required String needsIndex,
    required String needsJob,
  }) {
    final theme = context.sewlect;
    final shadow = models.shadow;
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
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(l10n.localeName);
    final shadow = models.shadow;
    final active = models.roleOf(ModelRole.embedding)?.activeModel;

    return SewlectSectionCard(
      title: l10n.adminModelEmbedding,
      subtitle: active,
      child: Column(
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
              SewlectButton.primary(
                label: l10n.adminShadowActivate,
                hapticAction: SewlectHapticAction.apply,
                busy: busy,
                busyLabel: l10n.adminWorking,
                expand: true,
                onPressed: busy || !shadow.canActivate || embeddingJobRunning
                    ? null
                    : onActivate,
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
                    : onRollBack,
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
              onPressed: busy ? null : onDiscard,
            ),
          ],
          SizedBox(height: spacing.s8),
          SewlectButton.secondary(
            label: l10n.adminShadowFillNew,
            expand: true,
            onPressed: busy ? null : onFill,
          ),
        ],
      ),
    );
  }
}
