import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/atoms/progress/progress_fill.dart';
import 'package:sewlect_ui/src/atoms/progress/progress_track.dart';

class SewlectProgressBar extends StatelessWidget {
  const new({required this.value, required this.semanticLabel, super.key});

  final double? value;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    return Semantics(
      label: semanticLabel,
      child: Stack(
        children: [
          ProgressTrack(running: value == null),
          if (value != null)
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value.clamp(0, 1),
                child: const ProgressFill(),
              ),
            ),
        ],
      ),
    );
  }
}
