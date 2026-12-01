import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class GalleryItem extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.text.labelStrongMuted),
        SizedBox(height: theme.spacing.s8),
        child,
      ],
    );
  }
}
