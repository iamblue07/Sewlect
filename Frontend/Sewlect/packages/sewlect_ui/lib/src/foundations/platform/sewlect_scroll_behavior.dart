import 'package:flutter/widgets.dart';

class SewlectScrollBehavior extends ScrollBehavior {
  const new();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
