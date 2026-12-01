import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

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
        selectedIcon: (_) => const SewlectIcon(SewlectIconName.user),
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
            child: navigationShell,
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
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
