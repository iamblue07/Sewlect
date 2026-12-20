import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The icon of a job. Jobs that call a model get the orb.
class JobIcon extends StatelessWidget {
  const new({required this.kind, super.key});

  final AdminJobKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final size = theme.admin.jobIconSize;
    if (kind.usesAi) {
      return AiOrb(size: size);
    }
    return SizedBox.square(
      dimension: size,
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
