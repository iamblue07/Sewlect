import 'package:flutter/widgets.dart';

@immutable
final class GlassNavItem {
  const new({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final WidgetBuilder icon;
  final WidgetBuilder selectedIcon;
}
