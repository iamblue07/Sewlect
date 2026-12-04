import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedMessageSliver extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gutter = context.sewlect.spacing.screenGutter;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          gutter,
          gutter,
          MediaQuery.paddingOf(context).bottom + gutter,
        ),
        child: Center(child: child),
      ),
    );
  }
}
