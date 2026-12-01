import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptics.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/glass/glass_tier.dart';
import 'package:sewlect_ui/src/molecules/nav_bar/glass_nav_item.dart';

class GlassNavBar extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<GlassNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static double footprintOf(BuildContext context) =>
      context.sewlect.navBar.footprint;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final nav = theme.navBar;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        nav.sideMargin,
        0,
        nav.sideMargin,
        nav.bottomGap + MediaQuery.paddingOf(context).bottom,
      ),
      child: SizedBox(
        height: nav.height,
        child: GlassSurface(
          tier: GlassTier.floating,
          radius: theme.radii.pill,
          stitchColor: theme.colors.azure.withValues(alpha: nav.stitchOpacity),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.tabBar,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final (index, item) in items.indexed)
                  _GlassNavTab(
                    item: item,
                    selected: index == selectedIndex,
                    onTap: () => _select(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _select(int index) {
    if (index != selectedIndex) {
      unawaited(SewlectHaptics.selection());
    }
    onSelected(index);
  }
}

class _GlassNavTab extends StatelessWidget {
  const new({required this.item, required this.selected, required this.onTap});

  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final nav = theme.navBar;
    final color = selected ? theme.colors.azure : theme.colors.muted;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: selected,
      label: item.label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: nav.itemWidth,
            height: nav.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme(
                  data: IconThemeData(color: color, size: nav.iconSize),
                  child: Builder(
                    builder: selected ? item.selectedIcon : item.icon,
                  ),
                ),
                SizedBox(height: nav.labelGap),
                Text(
                  item.label,
                  style: theme.text.caption.copyWith(color: color),
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
