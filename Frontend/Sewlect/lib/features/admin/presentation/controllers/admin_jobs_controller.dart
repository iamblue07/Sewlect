import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_job_page.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_section_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/progress_polling.dart';
import 'package:sewlect/features/admin/presentation/state/admin_jobs_state.dart';

part 'admin_jobs_controller.g.dart';

/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.
@Riverpod(retry: noAutomaticRetry)
class AdminJobsController extends _$AdminJobsController {
  late VisibleForeground _gate;
  ProgressPolling<AdminJobPage>? _polling;
  final Set<String> _acting = {};

  @override
  Future<AdminJobsState> build(AdminSection section) async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    _polling = null;
    _acting.clear();
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final page = await _page(0);
    final loaded = AdminJobsState(
      jobs: page.items,
      page: page.page,
      hasMore: page.hasMore,
    );
    _follow(loaded);
    return loaded;
  }

  Future<AdminJobPage> _page(int page) => ref
      .read(adminJobsRepositoryProvider)
      .list(types: section.kinds, page: page);

  void setVisible({required bool visible}) {
    if (_gate.visible != visible) {
      _gate.visible = visible;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }

  bool isActing(String jobId) => _acting.contains(jobId);

  /// Resumes from the list, and shows the job as the server now has it.
  Future<void> resumeJob(String jobId) async {
    if (!_acting.add(jobId)) {
      return;
    }
    ref.notifyListeners();
    final toasts = ref.read(toastControllerProvider.notifier);
    AdminJob? changed;
    try {
      changed = await ref.read(adminJobsRepositoryProvider).resume(jobId);
    } on AppFailure catch (failure) {
      toasts.showAdminFailure(failure);
    } finally {
      _acting.remove(jobId);
    }
    if (!ref.mounted) {
      return;
    }
    final current = state.value;
    if (changed == null || current == null) {
      ref.notifyListeners();
      return;
    }
    final updated = current.copyWith(
      jobs: [
        for (final job in current.jobs)
          if (job.id == jobId) changed else job,
      ],
    );
    state = AsyncData(updated);
    _follow(updated);
    ref
      ..invalidate(adminOverviewControllerProvider)
      ..invalidate(adminSectionControllerProvider(section));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.loadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData(
      current.copyWith(loadingMore: true, loadMoreFailure: null),
    );
    try {
      final next = await _page(current.page + 1);
      if (!ref.mounted) {
        return;
      }
      final latest = state.value ?? current;
      final known = {for (final job in latest.jobs) job.id};
      state = AsyncData(
        latest.copyWith(
          jobs: [
            ...latest.jobs,
            for (final job in next.items)
              if (!known.contains(job.id)) job,
          ],
          page: next.page,
          hasMore: next.hasMore,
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

  void _follow(AdminJobsState loaded) {
    final polling = _polling ??= ProgressPolling<AdminJobPage>(
      foreground: _gate,
      fetch: () => _page(0),
      isFinished: (page) => !page.items.any((job) => job.status.active),
      fingerprint: (page) => page.items
          .where((job) => job.status.active)
          .map((job) => job.fingerprint)
          .join(';'),
      onResult: _merge,
      onError: (error) {
        if (error is AppFailure && ref.mounted) {
          ref.read(toastControllerProvider.notifier).showFailure(error);
        }
      },
    );
    // ignore: cascade_invocations, the declaration is a null-aware assignment.
    polling.stop();
    if (loaded.active.isNotEmpty) {
      polling.start();
    }
  }

  void _merge(AdminJobPage fresh) {
    final current = state.value;
    if (!ref.mounted || current == null) {
      return;
    }
    final updated = {for (final job in fresh.items) job.id: job};
    state = AsyncData(
      current.copyWith(
        jobs: [
          ...fresh.items,
          for (final job in current.jobs)
            if (!updated.containsKey(job.id)) job,
        ],
      ),
    );
  }
}
