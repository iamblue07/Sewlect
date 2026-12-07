import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The icon of a job. Jobs that call a model get the orb.
class JobIcon extends StatelessWidget {
  const new({required this.kind, super.key});

  final AdminJobKind kind;

  static const _size = 28.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    if (kind.usesAi) {
      return const AiOrb(size: _size);
    }
    return SizedBox.square(
      dimension: _size,
      child: Center(
        child: SewlectIcon(
          SewlectIconName.hanger,
          size: theme.icon.inlineSize,
          color: theme.colors.deepBlue,
        ),
      ),
    );
  }
}
