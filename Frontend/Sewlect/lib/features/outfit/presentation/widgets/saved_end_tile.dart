import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SavedEndTile extends StatelessWidget {
  const new({required this.failed, required this.onRetry, super.key});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;

    return GlassSurface(
      radius: theme.savedTile.frameRadius,
      padding: EdgeInsets.all(spacing.s12),
      child: Center(
        child: failed
            ? SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.savedLoadMoreFailed,
                      style: theme.text.body,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: spacing.s8),
                    SewlectButton.text(
                      label: l10n.failureRetry,
                      onPressed: onRetry,
                    ),
                  ],
                ),
              )
            : SewlectProgressBar(
                value: null,
                semanticLabel: l10n.failureRetrying,
              ),
      ),
    );
  }
}
