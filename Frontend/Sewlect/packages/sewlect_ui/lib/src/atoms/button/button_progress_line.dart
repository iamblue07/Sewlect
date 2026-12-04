import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class ButtonProgressLine extends StatelessWidget {
  const new({required this.value, super.key});

  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.button;
    final radius = BorderRadius.circular(spec.progressHeight);
    return SizedBox(
      height: spec.progressHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.white.withValues(
            alpha: spec.progressTrackOpacity,
          ),
          borderRadius: radius,
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value.clamp(0, 1),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.white,
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );
  }
}
