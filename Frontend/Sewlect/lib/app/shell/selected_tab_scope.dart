import 'package:flutter/widgets.dart';
import 'package:sewlect/app/shell/app_tab.dart';

class SelectedTabScope extends InheritedWidget {
  const new({required this.tab, required super.child, super.key});

  final AppTab tab;

  static AppTab? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SelectedTabScope>()?.tab;

  @override
  bool updateShouldNotify(SelectedTabScope oldWidget) => oldWidget.tab != tab;
}
