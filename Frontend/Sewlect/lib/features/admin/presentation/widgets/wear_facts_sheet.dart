import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/models/wear_fact.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';
import 'package:sewlect/features/admin/presentation/controllers/wear_facts_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/wear_facts_state.dart';
import 'package:sewlect/features/admin/presentation/state/wear_labels.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Opens the Fix facts sheet of a piece. Returns true when facts were saved.
Future<bool?> showWearFactsSheet(
  BuildContext context, {
  required String productId,
}) => showSewlectSheet<bool>(
  context: context,
  builder: (_) => WearFactsSheet(productId: productId),
);

/// Lets an admin correct the wear facts of one piece: each fact is a row with
/// where its value came from and a chip for every value it may take.
class WearFactsSheet extends ConsumerWidget {
  const new({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final provider = wearFactsControllerProvider(productId);
    final facts = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final state = facts.value;
    final changes = state?.pending.length ?? 0;

    Future<void> save() async {
      if (await controller.save() && context.mounted) {
        Navigator.of(context).pop(true);
      }
    }

    return PopScope(
      canPop: !(state?.saving ?? false),
      child: SewlectSheet(
        primary: state == null
            ? null
            : SewlectSheetAction(
                label: l10n.wearFactsSave(changes),
                busy: state.saving,
                busyLabel: l10n.wearFactsSaving,
                onPressed: changes == 0 || state.saving
                    ? null
                    : () => unawaited(save()),
              ),
        secondary: SewlectSheetAction(
          label: l10n.adminCancel,
          onPressed: state?.saving ?? false
              ? null
              : () => Navigator.of(context).pop(),
        ),
        child: switch (facts) {
          AsyncValue(:final value?) => _Loaded(
            state: value,
            onPick: controller.pick,
          ),
          AsyncValue(:final error?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(title: l10n.wearFactsTitle),
              SizedBox(height: spacing.s12),
              FailureErrorState(
                error: error,
                retrying: facts.isLoading,
                compact: true,
                onRetry: () => ref.invalidate(provider),
              ),
            ],
          ),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(title: l10n.wearFactsTitle),
              SizedBox(height: spacing.s12),
              SewlectSkeleton.text(style: theme.text.label, lines: 2),
              SizedBox(height: spacing.s16),
              for (var row = 0; row < 3; row++) ...[
                SewlectSkeleton.text(style: theme.text.labelStrongMuted),
                SizedBox(height: spacing.s8),
                SewlectSkeleton.text(style: theme.text.body),
                SizedBox(height: spacing.s16),
              ],
            ],
          ),
        },
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: context.sewlect.text.titleSmall,
      textAlign: TextAlign.center,
    ),
  );
}

class _Loaded extends StatelessWidget {
  const new({required this.state, required this.onPick});

  final WearFactsState state;
  final void Function(WearAttribute attribute, String value) onPick;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final profile = state.profile;
    final facts = [...profile.facts]
      ..sort((a, b) => a.attribute.index.compareTo(b.attribute.index));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(title: profile.name ?? l10n.wearFactsTitle),
        SizedBox(height: spacing.s4),
        Text(
          _kind(l10n, profile),
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
        Text(
          switch (profile.profiledAt) {
            final at? => l10n.wearFactsProfiledOn(
              DateFormat.yMMMd().format(at),
            ),
            null => l10n.wearFactsNotProfiled,
          },
          style: theme.text.labelMuted,
          textAlign: TextAlign.center,
        ),
        for (final fact in facts) ...[
          SizedBox(height: spacing.s16),
          _FactRow(
            fact: fact,
            picked: state.pending[fact.attribute],
            enabled: !state.saving,
            onPick: (value) => onPick(fact.attribute, value),
          ),
        ],
        if (state.refused case final refused?) ...[
          SizedBox(height: spacing.s16),
          Semantics(
            liveRegion: true,
            child: SewlectNotice(
              message: refused.fieldErrors.isEmpty
                  ? (refused.message ?? l10n.failureValidation)
                  : refused.fieldErrors.values.join('\n'),
            ),
          ),
        ],
      ],
    );
  }

  static String _kind(AppLocalizations l10n, WearProfile profile) =>
      joinParts(l10n, [
        profile.articleType,
        if (AuditRole.fromWire(profile.garmentRole) case final role?)
          l10n.roleLabel(role),
      ]);
}

class _FactRow extends StatelessWidget {
  const new({
    required this.fact,
    required this.picked,
    required this.enabled,
    required this.onPick,
  });

  final WearFact fact;

  /// The value picked for this fact and not saved yet.
  final String? picked;
  final bool enabled;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final pending = picked != null;
    final shown = picked ?? fact.value;
    final label = l10n.wearAttributeLabel(fact.attribute);
    final tag = l10n.wearSourceTag(fact, pending: pending);
    final spoken = l10n.wearSourceSpoken(fact, pending: pending);

    return Semantics(
      container: true,
      role: SemanticsRole.radioGroup,
      label: spoken == null ? label : l10n.wearFactGroupLabel(label, spoken),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: theme.text.labelStrongMuted),
                ),
                if (tag != null)
                  SewlectChip.display(label: tag, selected: pending),
              ],
            ),
          ),
          SizedBox(height: spacing.s8),
          Wrap(
            spacing: spacing.s8,
            runSpacing: spacing.s8,
            children: [
              for (final option in fact.options)
                SewlectChip.selectable(
                  label: l10n.wearValueLabel(option),
                  selected: option == shown,
                  onChanged: enabled ? (_) => onPick(option) : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
