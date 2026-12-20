import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_audit_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/audit_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/bulk_apply_sheet.dart';
import 'package:sewlect/features/admin/presentation/widgets/reviewed_audit_tile.dart';
import 'package:sewlect/features/admin/presentation/widgets/vocabulary_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AdminAuditPage extends ConsumerWidget {
  const new({required this.onBack, required this.onOpenJob, super.key});

  final VoidCallback onBack;
  final ValueChanged<String> onOpenJob;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final queue = ref.watch(adminAuditControllerProvider);
    final controller = ref.read(adminAuditControllerProvider.notifier);

    Future<void> bulk() async {
      final id = await showBulkApplySheet(context);
      if (id != null && context.mounted) {
        onOpenJob(id);
      }
    }

    return AdminScaffold(
      title: l10n.adminAuditTitle,
      onBack: onBack,
      action: SewlectIconButton.glass(
        icon: SewlectIconName.spark,
        semanticLabel: l10n.adminBulkAction,
        onPressed: () => unawaited(bulk()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.screenGutter,
              spacing.s8,
              spacing.screenGutter,
              spacing.s8,
            ),
            child: SewlectSegmentedControl(
              segments: [l10n.adminAuditQueue, l10n.adminAuditReviewedTab],
              selectedIndex: (queue.value?.reviewed ?? false) ? 1 : 0,
              onChanged: (index) =>
                  unawaited(controller.showReviewed(reviewed: index == 1)),
            ),
          ),
          Expanded(
            child: switch (queue) {
              AsyncValue(:final value?) => _Body(state: value),
              AsyncValue(:final error?) => Center(
                child: Padding(
                  padding: EdgeInsets.all(spacing.screenGutter),
                  child: FailureErrorState(
                    error: error,
                    retrying: queue.isLoading,
                    onRetry: () => ref.invalidate(adminAuditControllerProvider),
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
          ),
        ],
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const new({required this.state});

  final AuditQueueState state;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  /// The filters stay out of the way until asked for.
  bool _filtersOpen = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final controller = ref.read(adminAuditControllerProvider.notifier);
    final audits = state.audits;

    if (state.reviewed) {
      return AdminScroll(
        onRefresh: controller.refresh,
        children: [
          if (audits.items.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: spacing.s32),
              child: Text(
                l10n.adminAuditEmptyReviewed,
                style: theme.text.bodyMuted,
                textAlign: TextAlign.center,
              ),
            ),
          for (final audit in audits.items)
            ReviewedAuditTile(
              key: ValueKey(audit.auditId),
              audit: audit,
              acting: state.isActing(audit.auditId),
              onUndo: () => unawaited(
                audit.reviewStatus == AuditReviewStatus.applied
                    ? controller.revert(audit)
                    : controller.reopen(audit),
              ),
            ),
          if (audits.loadMoreFailure case final failure?)
            SewlectNotice(message: failure.userMessage(l10n)),
          if (audits.hasMore)
            SewlectButton.secondary(
              label: l10n.adminLoadMore,
              busy: audits.loadingMore,
              busyLabel: l10n.adminLoading,
              expand: true,
              onPressed: audits.loadingMore
                  ? null
                  : () => unawaited(controller.retryLoadMore()),
            ),
        ],
      );
    }

    final current = audits.items.firstOrNull;
    final filtersOn = [state.verdict, state.role].nonNulls.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.screenGutter,
            vertical: spacing.s4,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.adminAuditCount(audits.totalCount),
                  style: theme.text.labelStrongMuted,
                ),
              ),
              SewlectButton.text(
                label: _filtersOpen
                    ? l10n.adminAuditHideFilters
                    : l10n.adminAuditShowFilters(filtersOn),
                size: SewlectButtonSize.compact,
                onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
              ),
            ],
          ),
        ),
        if (_filtersOpen) _Filters(state: state),
        Expanded(
          child: current == null
              ? Center(
                  child: Text(
                    audits.loadingMore
                        ? l10n.adminLoading
                        : l10n.adminAuditEmpty,
                    style: theme.text.bodyMuted,
                  ),
                )
              : _Card(state: state, audit: current),
        ),
      ],
    );
  }
}

class _Filters extends ConsumerWidget {
  const new({required this.state});

  final AuditQueueState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    final controller = ref.read(adminAuditControllerProvider.notifier);

    Future<void> filter({AuditVerdict? verdict, AuditRole? role}) =>
        controller.filter(verdict: verdict, role: role);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
      child: Wrap(
        spacing: spacing.s8,
        runSpacing: spacing.s8,
        children: [
          SewlectChip.selectable(
            label: l10n.adminAuditAllVerdicts,
            selected: state.verdict == null,
            onChanged: (_) => unawaited(filter(role: state.role)),
          ),
          for (final verdict in [
            AuditVerdict.fix,
            AuditVerdict.review,
            AuditVerdict.retire,
          ])
            SewlectChip.selectable(
              label: l10n.verdictLabel(verdict),
              selected: state.verdict == verdict,
              onChanged: (_) =>
                  unawaited(filter(verdict: verdict, role: state.role)),
            ),
          SewlectChip.selectable(
            label: l10n.adminAuditAllRoles,
            selected: state.role == null,
            onChanged: (_) => unawaited(filter(verdict: state.verdict)),
          ),
          for (final role in AuditRole.values)
            SewlectChip.selectable(
              label: l10n.roleLabel(role),
              selected: state.role == role,
              onChanged: (_) =>
                  unawaited(filter(verdict: state.verdict, role: role)),
            ),
        ],
      ),
    );
  }
}

class _Card extends ConsumerWidget {
  const new({required this.state, required this.audit});

  final AuditQueueState state;
  final CatalogAudit audit;

  Future<void> _change(
    BuildContext context,
    AdminAuditController controller,
    AuditAttribute attribute,
  ) async {
    final value = await showVocabularySheet(
      context,
      attribute: attribute,
      selected: audit.currentValueOf(attribute),
    );
    if (value != null) {
      controller.chooseValue(audit, attribute, value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final controller = ref.read(adminAuditControllerProvider.notifier);
    final motion = context.sewlectMotion;

    Widget swipeBackground(String label, {required Alignment alignment}) =>
        Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.s24),
            child: Text(label, style: theme.text.titleSmall),
          ),
        );

    final card = AuditCard(
      audit: audit,
      draft: state.draftOf(audit.auditId),
      acting: state.isActing(audit.auditId),
      onToggle: (attribute) =>
          controller.toggleChange(audit.auditId, attribute),
      onPick: (attribute, value) =>
          controller.chooseValue(audit, attribute, value),
      onClear: (attribute) => controller.clearValue(audit.auditId, attribute),
      onChange: (attribute) =>
          unawaited(_change(context, controller, attribute)),
      onApply: () => unawaited(controller.apply(audit)),
      onRetire: () => unawaited(controller.retire(audit)),
      onDismiss: () => unawaited(controller.dismiss(audit)),
    );

    return AnimatedSwitcher(
      duration: motion.duration(SewlectDuration.medium),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: const Offset(0.2, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: SingleChildScrollView(
        key: ValueKey(audit.auditId),
        padding: EdgeInsets.fromLTRB(
          spacing.screenGutter,
          spacing.s8,
          spacing.screenGutter,
          spacing.s16 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Dismissible(
          key: ValueKey('swipe-${audit.auditId}'),
          direction: audit.verdict.swipeable
              ? DismissDirection.horizontal
              : DismissDirection.none,
          background: swipeBackground(
            l10n.adminAuditSwipeApply,
            alignment: Alignment.centerLeft,
          ),
          secondaryBackground: swipeBackground(
            l10n.adminAuditSwipeDismiss,
            alignment: Alignment.centerRight,
          ),
          confirmDismiss: (direction) async {
            unawaited(SewlectHaptics.action(SewlectHapticAction.swipeCommit));
            if (direction == DismissDirection.startToEnd) {
              await controller.apply(audit);
            } else {
              await controller.dismiss(audit);
            }
            return false;
          },
          child: card,
        ),
      ),
    );
  }
}
