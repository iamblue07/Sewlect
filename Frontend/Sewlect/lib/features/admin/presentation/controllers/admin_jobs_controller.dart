import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/models/admin_job_page.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/progress_polling.dart';
import 'package:sewlect/features/admin/presentation/state/admin_jobs_state.dart';

part 'admin_jobs_controller.g.dart';

/// The list of jobs, newest first. Running ones keep their progress fresh while
/// the page is visible.
@Riverpod(retry: noAutomaticRetry)
class AdminJobsController extends _$AdminJobsController {
  late VisibleForeground _gate;
  ProgressPolling<AdminJobPage>? _polling;
  final Set<String> _acting = {};

  @override
  Future<AdminJobsState> build() async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    _polling = null;
    _acting.clear();
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final page = await ref.read(adminJobsRepositoryProvider).list();
    final loaded = AdminJobsState(
      jobs: page.items,
      page: page.page,
      hasMore: page.hasMore,
    );
    _follow(loaded);
    return loaded;
  }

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

  Future<void> cancelJob(String jobId) =>
      _actOn(jobId, () => ref.read(adminJobsRepositoryProvider).cancel(jobId));

  Future<void> resumeJob(String jobId) =>
      _actOn(jobId, () => ref.read(adminJobsRepositoryProvider).resume(jobId));

  /// Cancels or resumes from the list, and shows the job as the server now
  /// has it.
  Future<void> _actOn(String jobId, Future<AdminJob> Function() call) async {
    if (!_acting.add(jobId)) {
      return;
    }
    ref.notifyListeners();
    final toasts = ref.read(toastControllerProvider.notifier);
    AdminJob? changed;
    try {
      changed = await call();
    } on AppFailure catch (failure) {
      toasts.showFailure(failure);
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
    ref.invalidate(adminOverviewControllerProvider);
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
      final next = await ref
          .read(adminJobsRepositoryProvider)
          .list(page: current.page + 1);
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
      fetch: () => ref.read(adminJobsRepositoryProvider).list(),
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
