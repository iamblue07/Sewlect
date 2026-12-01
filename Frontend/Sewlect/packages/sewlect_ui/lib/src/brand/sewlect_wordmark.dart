import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SewlectWordmark extends StatelessWidget {
  const new({this.size, super.key});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final gradient = theme.gradients.wordmark;
    return Semantics(
      label: 'Sewlect',
      child: ExcludeSemantics(
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: gradient.createShader,
          child: Text(
            'SEWLECT',
            style: theme.text.wordmark(size ?? theme.text.wordmarkSize),
            textScaler: TextScaler.noScaling,
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}
