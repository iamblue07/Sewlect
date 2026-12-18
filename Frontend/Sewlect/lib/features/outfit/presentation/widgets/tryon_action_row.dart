import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class TryonActionRow extends StatelessWidget {
  const new({
    required this.phase,
    required this.onTryOn,
    required this.onAdjust,
    this.access = TryonAccess.unknown,
    super.key,
  });

  final TryonPhase phase;
  final TryonAccess access;
  final VoidCallback onTryOn;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
      child: Row(
        children: [
          Expanded(
            child: switch (phase) {
              TryonChecking() => SewlectButton.primary(
                label: l10n.tryonTryItOn,
                busy: true,
                busyLabel: l10n.tryonChecking,
                onPressed: onTryOn,
                expand: true,
              ),
              TryonNone() || TryonFailed() => SewlectButton.primary(
                label: switch (access) {
                  TryonAccess.free => l10n.tryonTryItOnFree,
                  _ => l10n.tryonTryItOn,
                },
                icon: access == TryonAccess.locked
                    ? SewlectIconName.lock
                    : null,
                onPressed: onTryOn,
                expand: true,
              ),
              TryonRendering(:final status) => SewlectButton.progress(
                label: l10n.tryonRenderingPercent(
                  (status.progress * 100).round(),
                ),
                value: status.progress,
                onPressed: onTryOn,
                expand: true,
              ),
              TryonComplete() => SewlectButton.primary(
                label: l10n.tryonViewResults,
                onPressed: onTryOn,
                expand: true,
              ),
            },
          ),
          SizedBox(width: spacing.s8),
          Expanded(
            child: SewlectButton.secondary(
              label: l10n.tryonAdjust,
              onPressed: onAdjust,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}
