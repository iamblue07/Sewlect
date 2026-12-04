import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class StylistStartView extends StatelessWidget {
  const new({required this.onStarter, super.key});

  final ValueChanged<String>? onStarter;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spec = theme.stylist;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final onStarter = this.onStarter;
    final starters = [
      l10n.stylistStarterWedding,
      l10n.stylistStarterOffice,
      l10n.stylistStarterWeekend,
      l10n.stylistStarterGraduation,
    ];

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: AiOrb(size: spec.startOrbSize)),
            SizedBox(height: spacing.s24),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: spec.startMessageMaxWidth),
              child: Text(
                l10n.stylistGreeting,
                style: theme.text.title,
                textAlign: TextAlign.center,
              ),
            ),
            if (onStarter != null) ...[
              SizedBox(height: spacing.s24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: spacing.s8,
                runSpacing: spacing.s8,
                children: [
                  for (final starter in starters)
                    SewlectChip.action(
                      label: starter,
                      onPressed: () => onStarter(starter),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
