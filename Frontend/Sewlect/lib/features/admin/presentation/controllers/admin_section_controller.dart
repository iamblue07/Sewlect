import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';
import 'package:sewlect/core/polling/progress_polling.dart';
import 'package:sewlect/core/polling/visible_foreground.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/admin/data/repositories/admin_repository_providers.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';
import 'package:sewlect/features/admin/domain/repositories/admin_jobs_repository.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_failure_toast.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_section_state.dart';

part 'admin_section_controller.g.dart';

/// The jobs of one section. Its running ones are followed while the section is
/// on screen; when one ends, only this section reads its history again.
@Riverpod(retry: noAutomaticRetry)
class AdminSectionController extends _$AdminSectionController {
  static const historySize = 5;

  late VisibleForeground _gate;
  ProgressPolling<List<AdminJob>>? _polling;
  bool _visible = true;

  @override
  Future<AdminSectionState> build(AdminSection section) async {
    final gate = VisibleForeground(ref.watch(appForegroundProvider))
      ..visible = _visible;
    _gate = gate;
    _polling = null;
    ref.onDispose(() {
      _polling?.stop();
      gate.dispose();
    });
    final loaded = await _load();
    _follow(loaded);
    return loaded;
  }

  void setVisible({required bool visible}) {
    _visible = visible;
    if (_gate.visible != visible) {
      _gate.visible = visible;
    }
  }

  /// Reads the section again, keeping what is on screen if that fails.
  Future<void> reload() => _reload(const []);

  Future<void> cancelJob(String jobId) =>
      _act(jobId, (repository) => repository.cancel(jobId));

  Future<void> resumeJob(String jobId) =>
      _act(jobId, (repository) => repository.resume(jobId));

  Future<void> _reload(List<AdminJob> keep) async {
    final toasts = ref.read(toastControllerProvider.notifier);
    try {
      final loaded = await _load();
      if (!ref.mounted) {
        return;
      }
      final shown = {for (final job in loaded.running) job.id};
      final next = loaded.copyWith(
        running: [
          ...loaded.running,
          for (final job in keep)
            if (!shown.contains(job.id)) job,
        ],
        acting: state.value?.acting ?? const {},
      );
      state = AsyncData(next);
      _follow(next);
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        toasts.showAdminFailure(failure);
      }
    }
  }

  Future<AdminSectionState> _load() async {
    if (section.kinds.isEmpty) {
      return const AdminSectionState();
    }
    final active = _activeFromOverview();
    final page = await ref
        .read(adminJobsRepositoryProvider)
        .list(types: section.kinds, size: historySize);
    final running = {for (final job in await active) job.id: job};
    for (final job in page.items) {
      if (job.status.active) {
        running[job.id] = job;
      } else {
        running.remove(job.id);
      }
    }
    return AdminSectionState(history: page.items, running: [...running.values]);
  }

  /// A resumed job can be older than the latest few; the overview still lists
  /// it while it runs. Without the overview the section still shows its
  /// history, which lists every job that started recently, running or not.
  Future<List<AdminJob>> _activeFromOverview() async {
    try {
      final overview = await ref.read(adminOverviewControllerProvider.future);
      return [
        for (final job in overview.jobs)
          if (section.kinds.contains(job.kind)) job,
      ];
    } on AppFailure {
      return const [];
    }
  }

  Future<void> _act(
    String jobId,
    Future<AdminJob> Function(AdminJobsRepository repository) call,
  ) async {
    final current = state.value;
    if (current == null || current.acting.contains(jobId)) {
      return;
    }
    state = AsyncData(current.copyWith(acting: {...current.acting, jobId}));
    final toasts = ref.read(toastControllerProvider.notifier);
    AdminJob? changed;
    try {
      changed = await call(ref.read(adminJobsRepositoryProvider));
    } on AppFailure catch (failure) {
      toasts.showAdminFailure(failure);
    }
    final latest = state.value;
    if (!ref.mounted || latest == null) {
      return;
    }
    var next = latest.copyWith(acting: {...latest.acting}..remove(jobId));
    if (changed case final job?) {
      next = next.copyWith(
        history: [
          for (final item in next.history)
            if (item.id == jobId) job else item,
        ],
        running: [
          for (final item in next.running)
            if (item.id != jobId) item,
          if (job.status.active) job,
        ],
      );
    }
    state = AsyncData(next);
    if (changed != null) {
      _follow(next);
      unawaited(ref.read(adminOverviewControllerProvider.notifier).refresh());
    }
  }

  void _follow(AdminSectionState loaded) {
    final polling = _polling ??= ProgressPolling<List<AdminJob>>(
      foreground: _gate,
      fetch: () => Future.wait([
        for (final job in state.value?.active ?? loaded.active)
          ref.read(adminJobsRepositoryProvider).get(job.id),
      ]),
      isFinished: (jobs) => jobs.every((job) => job.status.settled),
      fingerprint: (jobs) => jobs.map((job) => job.fingerprint).join(';'),
      cadence: PollCadence.adminJobs,
      onResult: _onPolled,
      onError: (error) {
        if (error is AppFailure && ref.mounted) {
          ref.read(toastControllerProvider.notifier).showAdminFailure(error);
        }
      },
    );
    // ignore: cascade_invocations, the declaration is a null-aware assignment.
    polling.stop();
    if (loaded.active.isNotEmpty) {
      polling.start();
    }
  }

  void _onPolled(List<AdminJob> jobs) {
    final current = state.value;
    if (!ref.mounted || current == null) {
      return;
    }
    final byId = {for (final job in jobs) job.id: job};
    final ended = [
      for (final job in current.active)
        if (byId[job.id]?.status.settled ?? false) byId[job.id]!,
    ];
    final running = [for (final job in current.running) byId[job.id] ?? job];
    state = AsyncData(current.copyWith(running: running));
    if (ended.isEmpty) {
      return;
    }
    unawaited(
      _reload([
        for (final job in running)
          if (job.status == AdminJobStatus.failed ||
              job.status == AdminJobStatus.interrupted)
            job,
      ]),
    );
    unawaited(ref.read(adminOverviewControllerProvider.notifier).refresh());
  }
}
