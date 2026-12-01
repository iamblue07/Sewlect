import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AuthBrandHeader extends StatelessWidget {
  const new({required this.tagline, super.key});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SewlectMark(size: theme.brand.authMarkSize),
            SizedBox(width: spacing.s12),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: SewlectWordmark(size: theme.brand.authWordmarkSize),
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.s8),
        Text(tagline, style: theme.text.bodyMuted),
      ],
    );
  }
}
