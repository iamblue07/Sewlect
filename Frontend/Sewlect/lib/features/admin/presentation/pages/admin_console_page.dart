import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/polling/polling_visibility.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_job_starter.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_overview_controller.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_section_controller.dart';
import 'package:sewlect/features/admin/presentation/state/section_status.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_scaffold.dart';
import 'package:sewlect/features/admin/presentation/widgets/console_section.dart';
import 'package:sewlect/features/admin/presentation/widgets/console_top.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The console: one scrolling page with a section per feature.
class AdminConsolePage extends ConsumerStatefulWidget {
  const new({
    required this.onBack,
    required this.onOpenJob,
    required this.onOpenHistory,
    required this.onOpenAudit,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onOpenJob;
  final ValueChanged<AdminSection> onOpenHistory;
  final VoidCallback onOpenAudit;

  @override
  ConsumerState<AdminConsolePage> createState() => _AdminConsolePageState();
}

class _AdminConsolePageState extends ConsumerState<AdminConsolePage> {
  final GlobalKey _viewport = GlobalKey();
  final Map<AdminSection, GlobalKey> _keys = {
    for (final section in AdminSection.values) section: GlobalKey(),
  };
  AdminSection _current = AdminSection.embeddings;

  /// A tapped chip stays highlighted until the next drag: the last sections
  /// can't always reach the top.
  AdminSection? _chosen;
  bool _pageVisible = true;
  bool _spying = false;

  /// Looks, after the next frame, at which sections are on screen.
  void _spy() {
    if (_spying) {
      return;
    }
    _spying = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _spying = false;
        if (mounted) {
          _look();
        }
      })
      ..ensureVisualUpdate();
  }

  void _look() {
    final view = _viewport.currentContext?.findRenderObject();
    if (view is! RenderBox || !view.hasSize) {
      return;
    }
    var current = AdminSection.embeddings;
    var atStart = true;
    var atEnd = false;
    for (final section in AdminSection.values) {
      final context = _keys[section]!.currentContext;
      final box = context?.findRenderObject();
      if (context == null || box is! RenderBox || !box.hasSize) {
        return;
      }
      final top = box.localToGlobal(Offset.zero, ancestor: view).dy;
      final onScreen = top < view.size.height && top + box.size.height > 0;
      ref
          .read(adminSectionControllerProvider(section).notifier)
          .setVisible(visible: _pageVisible && onScreen);
      if (top <= view.size.height / 3) {
        current = section;
      }
      final position = Scrollable.of(context).position;
      atStart = position.pixels <= 0;
      atEnd = !atStart && position.extentAfter < 1;
    }
    final next =
        _chosen ??
        (atStart
            ? AdminSection.values.first
            : atEnd
            ? AdminSection.values.last
            : current);
    if (next != _current) {
      setState(() => _current = next);
    }
  }

  void _select(AdminSection section) {
    final target = _keys[section]!.currentContext;
    if (target == null) {
      return;
    }
    _chosen = section;
    setState(() => _current = section);
    final motion = context.sewlectMotion;
    Scrollable.ensureVisible(
      target,
      duration: motion.duration(SewlectDuration.medium),
      curve: motion.curve,
    );
  }

  Future<void> _refresh() async {
    ref.invalidate(adminJobTypesProvider);
    await ref.read(adminOverviewControllerProvider.notifier).refresh();
    if (!mounted) {
      return;
    }
    for (final section in AdminSection.values) {
      unawaited(
        ref.read(adminSectionControllerProvider(section).notifier).reload(),
      );
    }
  }

  void _onPage(bool visible) {
    final returned = visible && !_pageVisible;
    _pageVisible = visible;
    if (returned && ref.read(adminOverviewControllerProvider).hasValue) {
      unawaited(_refresh());
    }
    _spy();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    final overview = ref.watch(adminOverviewControllerProvider);

    return PollingVisibility(
      subject: 'console',
      onVisibility: _onPage,
      child: AdminScaffold(
        title: l10n.adminConsoleTitle,
        onBack: widget.onBack,
        child: switch (overview) {
          AsyncValue(:final value?) => _console(context, value),
          AsyncValue(:final error?) => Center(
            child: Padding(
              padding: EdgeInsets.all(spacing.screenGutter),
              child: FailureErrorState(
                error: error,
                retrying: overview.isLoading,
                onRetry: () => ref.invalidate(adminOverviewControllerProvider),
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
    );
  }

  Widget _console(BuildContext context, AdminOverview overview) {
    final spacing = context.sewlect.spacing;
    final types = ref.watch(adminJobTypesProvider).value ?? const [];
    final statuses = {
      for (final section in AdminSection.values)
        section: SectionStatus.of(
          section,
          ref.watch(adminSectionControllerProvider(section)).value,
          types,
        ),
    };
    _spy();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
          child: HealthLine(health: overview.health),
        ),
        SizedBox(height: spacing.s8),
        SectionChips(
          current: _current,
          statuses: statuses,
          onSelected: _select,
        ),
        SizedBox(height: spacing.s8),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _chosen = null;
              }
              _spy();
              return false;
            },
            child: SewlectPullToRefresh(
              onRefresh: () => unawaited(_refresh()),
              child: SingleChildScrollView(
                key: _viewport,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  spacing.screenGutter,
                  spacing.s8,
                  spacing.screenGutter,
                  spacing.s16 + MediaQuery.paddingOf(context).bottom,
                ),
                // Every section stays built, so a chip can scroll to it.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final section in AdminSection.values) ...[
                      if (section.index > 0) SizedBox(height: spacing.s16 * 2),
                      ConsoleSection(
                        key: _keys[section],
                        section: section,
                        overview: overview,
                        onOpenJob: widget.onOpenJob,
                        onOpenHistory: widget.onOpenHistory,
                        onOpenAudit: widget.onOpenAudit,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
