import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSearchMessage extends StatelessWidget {
  const new({
    required this.message,
    required this.onBack,
    this.onRetry,
    this.correlationId,
    super.key,
  });

  final String message;
  final VoidCallback onBack;
  final VoidCallback? onRetry;
  final String? correlationId;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final onRetry = this.onRetry;
    return GlassSurface(
      radius: theme.radii.panel,
      padding: EdgeInsets.all(spacing.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ExcludeSemantics(
              child: SewlectIcon(
                SewlectIconName.search,
                size: theme.emptyState.iconSize,
                color: theme.colors.muted,
              ),
            ),
          ),
          SizedBox(height: spacing.s16),
          if (onRetry == null) ...[
            Text(message, style: theme.text.body, textAlign: TextAlign.center),
            SizedBox(height: spacing.s16),
            SewlectButton.secondary(
              label: l10n.feedSearchBackToFeed,
              onPressed: onBack,
            ),
          ] else ...[
            SewlectErrorState(
              message: message,
              retryLabel: l10n.failureRetry,
              onRetry: onRetry,
              detailsLabel: l10n.toastDetails,
              hideDetailsLabel: l10n.toastHideDetails,
              detail: switch (correlationId) {
                final id? => l10n.toastReference(id),
                null => null,
              },
            ),
            SizedBox(height: spacing.s8),
            SewlectButton.text(
              label: l10n.feedSearchBackToFeed,
              onPressed: onBack,
            ),
          ],
        ],
      ),
    );
  }
}
