import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_action.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/l10n/localized_text.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_review_status.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_audit_repository.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';

part 'admin_audit_controller.g.dart';

/// The review queue: open audits worst first, or the ones already decided.
@Riverpod(retry: noAutomaticRetry)
class AdminAuditController extends _$AdminAuditController {
  /// When fewer cards than this are left, the next ones are fetched.
  static const prefetchBelow = 5;

  static const List<AuditReviewStatus> _decided = [
    AuditReviewStatus.applied,
    AuditReviewStatus.retired,
    AuditReviewStatus.dismissed,
  ];

  AuditVerdict? _verdict;
  AuditRole? _role;
  bool _reviewed = false;

  @override
  Future<AuditQueueState> build() {
    _verdict = null;
    _role = null;
    _reviewed = false;
    return _load();
  }

  Future<void> filter({AuditVerdict? verdict, AuditRole? role}) async {
    _verdict = verdict;
    _role = role;
    await _reload();
  }

  Future<void> showReviewed({required bool reviewed}) async {
    if (_reviewed == reviewed) {
      return;
    }
    _reviewed = reviewed;
    await _reload();
  }

  Future<void> refresh() => _reload();

  Future<void> _reload() async {
    state = await AsyncValue.guard(_load);
  }

  Future<AuditQueueState> _load() async {
    final repository = ref.read(adminAuditRepositoryProvider);
    if (_reviewed) {
      final pages = await Future.wait([
        for (final status in _decided) repository.list(status: status),
      ]);
      return AuditQueueState(
        items: _byReviewTime([for (final page in pages) ...page.items]),
        total: pages.fold(0, (sum, page) => sum + page.totalElements),
        page: 0,
        hasMore: pages.any((page) => page.hasMore),
        reviewed: true,
      );
    }
    final page = await repository.list(verdict: _verdict, role: _role);
    return AuditQueueState(
      items: page.items,
      total: page.totalElements,
      page: 0,
      hasMore: page.hasMore,
      verdict: _verdict,
      role: _role,
    );
  }

  static List<CatalogAudit> _byReviewTime(List<CatalogAudit> audits) => audits
    ..sort(
      (a, b) =>
          (b.reviewedAt ?? b.createdAt).compareTo(a.reviewedAt ?? a.createdAt),
    );

  /// Fetches the next cards. Decided cards leave the open set, so the open
  /// queue always asks for its first page again and keeps what it has not seen.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    final repository = ref.read(adminAuditRepositoryProvider);
    try {
      final AuditState next;
      if (current.reviewed) {
        final pages = await Future.wait([
          for (final status in _decided)
            repository.list(status: status, page: current.page + 1),
        ]);
        next = (
          items: [for (final page in pages) ...page.items],
          total: pages.fold(0, (sum, page) => sum + page.totalElements),
          page: current.page + 1,
          hasMore: pages.any((page) => page.hasMore),
        );
      } else {
        final page = await repository.list(
          verdict: current.verdict,
          role: current.role,
        );
        next = (
          items: page.items,
          total: page.totalElements,
          page: 0,
          hasMore: false,
        );
      }
      if (!ref.mounted) {
        return;
      }
      final latest = state.value ?? current;
      final known = {for (final audit in latest.items) audit.auditId};
      final fresh = [
        for (final audit in next.items)
          if (!known.contains(audit.auditId)) audit,
      ];
      final items = [...latest.items, ...fresh];
      state = AsyncData(
        latest.copyWith(
          items: latest.reviewed ? _byReviewTime(items) : items,
          total: next.total,
          page: next.page,
          hasMore: latest.reviewed ? next.hasMore : next.total > items.length,
          loadingMore: false,
        ),
      );
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        state = AsyncData(
          (state.value ?? current).copyWith(
            loadingMore: false,
            loadMoreFailure: failure,
          ),
        );
      }
    }
  }

  void toggleChange(String auditId, AuditAttribute attribute) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final draft = current.draftOf(auditId);
    final off = {...draft.off};
    if (!off.remove(attribute)) {
      off.add(attribute);
    }
    _setDraft(current, auditId, draft.copyWith(off: off));
  }

  /// Takes a value for an attribute. The current value clears the change, and
  /// the judge's own value is its suggestion rather than an edit.
  void chooseValue(CatalogAudit audit, AuditAttribute attribute, String value) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final draft = current.draftOf(audit.auditId);
    final edits = {...draft.edits}..remove(attribute);
    final off = {...draft.off}..remove(attribute);
    final proposed = audit.proposedFor(attribute);
    if (value == audit.currentValueOf(attribute)) {
      if (proposed != null) {
        off.add(attribute);
      }
    } else if (value != proposed) {
      edits[attribute] = value;
    }
    _setDraft(current, audit.auditId, draft.copyWith(edits: edits, off: off));
  }

  /// Drops a picked value, going back to what the judge proposed, if anything.
  void clearValue(String auditId, AuditAttribute attribute) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final draft = current.draftOf(auditId);
    _setDraft(
      current,
      auditId,
      draft.copyWith(edits: {...draft.edits}..remove(attribute)),
    );
  }

  void _setDraft(AuditQueueState current, String auditId, AuditDraft draft) {
    state = AsyncData(
      current.copyWith(drafts: {...current.drafts, auditId: draft}),
    );
  }

  /// Applies the card's changes as shown. Nothing is sent when every change is
  /// switched off.
  Future<bool> apply(CatalogAudit audit) {
    final changes = state.value?.draftOf(audit.auditId).changesFor(audit);
    if (changes == null || changes.isEmpty) {
      return Future.value(false);
    }
    return _decide(
      audit,
      (repository) => repository.apply(audit.auditId, changes),
      message: (l10n) => l10n.adminAuditApplied,
      undo: (repository) => repository.revert(audit.auditId),
    );
  }

  Future<bool> retire(CatalogAudit audit) => _decide(
    audit,
    (repository) => repository.retire(audit.auditId),
    message: (l10n) => l10n.adminAuditRetired,
    undo: (repository) => repository.reopen(audit.auditId),
  );

  Future<bool> dismiss(CatalogAudit audit) => _decide(
    audit,
    (repository) => repository.dismiss(audit.auditId),
    message: (l10n) => l10n.adminAuditDismissed,
    undo: (repository) => repository.reopen(audit.auditId),
  );

  /// From the reviewed list: puts an applied audit back in the queue.
  Future<bool> revert(CatalogAudit audit) => _decide(
    audit,
    (repository) => repository.revert(audit.auditId),
    message: (l10n) => l10n.adminAuditReverted,
  );

  /// From the reviewed list: puts a retired or dismissed audit back.
  Future<bool> reopen(CatalogAudit audit) => _decide(
    audit,
    (repository) => repository.reopen(audit.auditId),
    message: (l10n) => l10n.adminAuditReopened,
  );

  Future<bool> _decide(
    CatalogAudit audit,
    Future<CatalogAudit> Function(AdminAuditRepository repository) call, {
    required LocalizedText message,
    Future<CatalogAudit> Function(AdminAuditRepository repository)? undo,
  }) async {
    final current = state.value;
    if (current == null || current.isActing(audit.auditId)) {
      return false;
    }
    state = AsyncData(
      current.copyWith(acting: {...current.acting, audit.auditId}),
    );
    final toasts = ref.read(toastControllerProvider.notifier);
    final repository = ref.read(adminAuditRepositoryProvider);
    try {
      await call(repository);
      if (!ref.mounted) {
        return true;
      }
      _remove(audit.auditId);
      ref.invalidate(adminOverviewControllerProvider);
      toasts.show(
        message,
        // The review buttons are at the bottom.
        atTop: true,
        action: undo == null
            ? null
            : ToastAction(
                label: (l10n) => l10n.adminUndo,
                onPressed: () => unawaited(_undo(audit, undo)),
              ),
      );
      unawaited(Future<void>(_prefetch));
      return true;
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        _release(audit.auditId);
        toasts.showFailure(failure);
      }
      return false;
    }
  }

  Future<void> _undo(
    CatalogAudit audit,
    Future<CatalogAudit> Function(AdminAuditRepository repository) call,
  ) async {
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final restored = await call(ref.read(adminAuditRepositoryProvider));
      if (!ref.mounted) {
        return;
      }
      final current = state.value;
      if (current != null && !current.reviewed) {
        state = AsyncData(
          current.copyWith(
            items: [
              restored,
              for (final item in current.items)
                if (item.auditId != restored.auditId) item,
            ],
            total: current.total + 1,
          ),
        );
      }
      ref.invalidate(adminOverviewControllerProvider);
    } on AppFailure catch (failure) {
      toasts.showFailure(failure);
    }
  }

  void _remove(String auditId) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.auditId != auditId) item,
        ],
        total: current.total > 0 ? current.total - 1 : 0,
        acting: {...current.acting}..remove(auditId),
        drafts: {...current.drafts}..remove(auditId),
      ),
    );
  }

  void _release(String auditId) {
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(acting: {...current.acting}..remove(auditId)),
      );
    }
  }

  void _prefetch() {
    final current = state.value;
    if (ref.mounted &&
        current != null &&
        current.items.length < prefetchBelow &&
        current.hasMore) {
      unawaited(loadMore());
    }
  }
}

typedef AuditState = ({
  List<CatalogAudit> items,
  int total,
  int page,
  bool hasMore,
});
