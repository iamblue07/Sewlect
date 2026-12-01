import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/progress/progress_fill.dart';
import 'package:sewlect_ui/src/atoms/progress/progress_track.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectStepProgress extends StatelessWidget {
  const new({
    required this.total,
    required this.completed,
    required this.semanticLabel,
    super.key,
  }) : assert(total > 0, 'A step progress needs at least one step.');

  final int total;
  final int completed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final gap = context.sewlect.progress.gap;
    return Semantics(
      label: semanticLabel,
      child: Row(
        children: [
          for (var step = 0; step < total; step++) ...[
            if (step > 0) SizedBox(width: gap),
            Expanded(
              child: step < completed
                  ? const ProgressFill()
                  : const ProgressTrack(),
            ),
          ],
        ],
      ),
    );
  }
}
