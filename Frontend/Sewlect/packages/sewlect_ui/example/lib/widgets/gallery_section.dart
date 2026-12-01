import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class GallerySection extends StatelessWidget {
  const new({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.text.display),
          SizedBox(height: theme.spacing.s12),
          for (final child in children) ...[
            child,
            SizedBox(height: theme.spacing.s16),
          ],
        ],
      ),
    );
  }
}
