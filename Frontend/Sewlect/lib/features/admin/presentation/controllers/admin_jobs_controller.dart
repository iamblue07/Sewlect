import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/core/paging/paged_list_state.dart';
import 'package:sewlect/core/paging/paged_loading.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';
import 'package:sewlect/core/polling/progress_polling.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_section_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_jobs_state.dart';

part 'admin_jobs_controller.g.dart';

/// One section's full history, newest first. Running jobs keep their progress
/// fresh while the page is visible.
@Riverpod(retry: noAutomaticRetry)
class AdminJobsController extends _$AdminJobsController
    with PagedLoading<AdminJob> {
  late VisibleForeground _gate;
  ProgressPolling<Paged<AdminJob>>? _polling;
  final Set<String> _acting = {};

  @override
  Future<AdminJobsState> build(AdminSection section) async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider));
    _gate = gate;
    _polling = null;
    _acting.clear();
    restartPaging();
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final loaded = AdminJobsState(jobs: firstPage(await fetchPage(0)));
    _follow(loaded);
    return loaded;
  }

  @override
  Future<Paged<AdminJob>> fetchPage(int pageIndex) => ref
      .read(adminJobsRepositoryProvider)
      .list(types: section.kinds, page: pageIndex);

  @override
  PagedListState<AdminJob>? get pagedList => state.value?.jobs;

  @override
  void writePagedList(PagedListState<AdminJob> list) {
    if (state.value case final current?) {
      state = AsyncData(current.copyWith(jobs: list));
    }
  }

  @override
  bool get pagingMounted => ref.mounted;

  @override
  Object pagedKey(AdminJob item) => item.id;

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
      jobs: current.jobs.copyWith(
        items: [
          for (final job in current.jobs.items)
            if (job.id == jobId) changed else job,
        ],
      ),
    );
    state = AsyncData(updated);
    _follow(updated);
    ref
      ..invalidate(adminOverviewControllerProvider)
      ..invalidate(adminSectionControllerProvider(section));
  }

  void _follow(AdminJobsState loaded) {
    final polling = _polling ??= ProgressPolling<Paged<AdminJob>>(
      foreground: _gate,
      fetch: () => fetchPage(0),
      isFinished: (page) => !page.items.any((job) => job.status.active),
      fingerprint: (page) => page.items
          .where((job) => job.status.active)
          .map((job) => job.fingerprint)
          .join(';'),
      cadence: PollCadence.adminJobs,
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

  void _merge(Paged<AdminJob> fresh) {
    final current = state.value;
    if (!ref.mounted || current == null) {
      return;
    }
    final updated = {for (final job in fresh.items) job.id: job};
    state = AsyncData(
      current.copyWith(
        jobs: current.jobs.copyWith(
          items: [
            ...fresh.items,
            for (final job in current.jobs.items)
              if (!updated.containsKey(job.id)) job,
          ],
        ),
      ),
    );
  }
}
