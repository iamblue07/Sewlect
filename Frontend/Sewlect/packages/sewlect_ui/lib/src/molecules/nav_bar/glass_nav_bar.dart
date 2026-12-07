import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptic_feedback.dart';
import 'package:sewlect_ui/src/foundations/haptics/sewlect_haptics.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_duration.dart';
import 'package:sewlect_ui/src/materials/glass/glass_surface.dart';
import 'package:sewlect_ui/src/materials/glass/glass_tier.dart';
import 'package:sewlect_ui/src/materials/stitch/dashed_path_painter.dart';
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
      unawaited(SewlectHaptics.action(SewlectHapticAction.select));
    }
    onSelected(index);
  }
}

class _GlassNavTab extends StatefulWidget {
  const new({required this.item, required this.selected, required this.onTap});

  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_GlassNavTab> createState() => _GlassNavTabState();
}

class _GlassNavTabState extends State<_GlassNavTab>
    with SingleTickerProviderStateMixin {
  /// How much of the stitch under the icon is sewn: all of it when the tab is
  /// selected, none when it isn't.
  late final AnimationController _sewn = AnimationController(
    vsync: this,
    value: widget.selected ? 1 : 0,
  );

  @override
  void didUpdateWidget(_GlassNavTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _sewn.animateTo(
        widget.selected ? 1 : 0,
        duration: context.sewlectMotion.duration(SewlectDuration.medium),
        curve: context.sewlectMotion.curve,
      );
    }
  }

  @override
  void dispose() {
    _sewn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final selected = widget.selected;
    final onTap = widget.onTap;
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
                AnimatedBuilder(
                  animation: _sewn,
                  builder: (context, child) => CustomPaint(
                    foregroundPainter: DashedPathPainter(
                      pathFor: (box) => Path()
                        ..moveTo(
                          box.width / 2 - nav.stitchWidth / 2,
                          box.height,
                        )
                        ..lineTo(
                          box.width / 2 + nav.stitchWidth / 2,
                          box.height,
                        ),
                      color: theme.colors.azure,
                      strokeWidth: theme.stitch.width,
                      dash: theme.stitch.dash,
                      gap: theme.stitch.gap,
                      progress: _sewn.value,
                    ),
                    child: child,
                  ),
                  child: IconTheme(
                    data: IconThemeData(color: color, size: nav.iconSize),
                    child: Builder(
                      builder: selected ? item.selectedIcon : item.icon,
                    ),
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
