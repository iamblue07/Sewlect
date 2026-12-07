import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/shell/app_tab.dart';
import 'package:sewlect/app/shell/nav_bar_presence.dart';
import 'package:sewlect/app/shell/selected_tab_scope.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AppShell extends ConsumerStatefulWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final NavBarPresence _presence = ref.read(
    navBarPresenceProvider.notifier,
  );

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    unawaited(Future.microtask(() => _presence.show(visible: visible)));
  }

  @override
  void dispose() {
    unawaited(Future.microtask(() => _presence.show(visible: false)));
    super.dispose();
  }

  static List<GlassNavItem> _items(BuildContext context) {
    final l10n = context.l10n;
    return [
      GlassNavItem(
        label: l10n.navFeed,
        icon: (_) => const SewlectIcon(SewlectIconName.home),
        selectedIcon: (_) =>
            const SewlectIcon(SewlectIconName.home, filled: true),
      ),
      GlassNavItem(
        label: l10n.navStylist,
        icon: (_) => const GlassNavOrbIcon(),
        selectedIcon: (_) => const GlassNavOrbIcon(),
      ),
      GlassNavItem(
        label: l10n.navSaved,
        icon: (_) => const SewlectIcon(SewlectIconName.bookmark),
        selectedIcon: (_) =>
            const SewlectIcon(SewlectIconName.bookmark, filled: true),
      ),
      GlassNavItem(
        label: l10n.navProfile,
        icon: (_) => const SewlectIcon(SewlectIconName.user),
        selectedIcon: (_) =>
            const SewlectIcon(SewlectIconName.user, filled: true),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final footprint = GlassNavBar.footprintOf(context);
    return Scaffold(
      body: Stack(
        children: [
          MediaQuery(
            data: mediaQuery.copyWith(
              padding: mediaQuery.padding.copyWith(
                bottom: mediaQuery.padding.bottom + footprint,
              ),
              viewPadding: mediaQuery.viewPadding.copyWith(
                bottom: mediaQuery.viewPadding.bottom + footprint,
              ),
            ),
            child: SelectedTabScope(
              tab: AppTab.values[navigationShell.currentIndex],
              child: navigationShell,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: GlassNavBar(
              items: _items(context),
              selectedIndex: navigationShell.currentIndex,
              onSelected: _goToBranch,
            ),
          ),
        ],
      ),
    );
  }

  void _goToBranch(int index) {
    final reselected = index == navigationShell.currentIndex;
    if (reselected && _askedToStay(index)) {
      return;
    }
    navigationShell.goBranch(index, initialLocation: reselected);
  }

  bool _askedToStay(int index) {
    final navigator =
        navigationShell.route.branches[index].navigatorKey.currentState;
    if (navigator == null) {
      return false;
    }
    Route<Object?>? top;
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    final guarded = switch (top) {
      final route? =>
        !route.isFirst && route.popDisposition == RoutePopDisposition.doNotPop,
      null => false,
    };
    if (guarded) {
      navigator.maybePop();
    }
    return guarded;
  }
}
