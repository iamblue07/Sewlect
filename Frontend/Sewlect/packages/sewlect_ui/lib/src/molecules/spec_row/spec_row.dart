import 'package:flutter/widgets.dart';
import 'package:sewlect_ui/src/foundations/theme/sewlect_context.dart';

class SpecRow extends StatelessWidget {
  const new({required this.label, required this.value, super.key});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: theme.look.specLabelWidth,
            child: Text(label, style: theme.text.labelMuted),
          ),
          SizedBox(width: theme.spacing.s8),
          Expanded(child: value),
        ],
      ),
    );
  }
}
