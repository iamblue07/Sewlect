import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectNotice extends StatelessWidget {
  const new({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.field;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colors.azure,
          width: spec.errorBorderWidth,
        ),
        borderRadius: BorderRadius.circular(theme.radii.smallTile),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spec.errorHorizontalPadding,
          vertical: spec.errorVerticalPadding,
        ),
        child: Text(message, style: theme.text.label),
      ),
    );
  }
}
