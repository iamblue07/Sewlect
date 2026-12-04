import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';
import 'package:sewlect_ui/src/materials/stitch/stitch_seam.dart';

class SewlectSectionHeader extends StatelessWidget {
  const new({required this.title, this.trailing, super.key});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: theme.text.title),
              ),
            ),
            if (trailing case final trailing?) ...[
              SizedBox(width: theme.spacing.s8),
              Text(trailing, style: theme.text.labelMuted),
            ],
          ],
        ),
        SizedBox(height: theme.spacing.s4),
        StitchSeam(width: theme.look.seamWidth),
      ],
    );
  }
}
