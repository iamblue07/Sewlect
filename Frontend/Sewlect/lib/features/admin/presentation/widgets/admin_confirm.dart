import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The question before cancelling a job.
Future<bool> confirmJobCancel(BuildContext context) {
  final l10n = context.l10n;
  return confirmAdminAction(
    context,
    title: l10n.adminJobCancelTitle,
    body: l10n.adminJobCancelBody,
    confirmLabel: l10n.adminJobCancelConfirm,
    keepLabel: l10n.adminJobKeep,
    danger: true,
  );
}

/// Asks before something that changes what everybody sees. Returns whether the
/// admin went ahead.
Future<bool> confirmAdminAction(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? body,
  String? keepLabel,
  bool danger = false,
}) async {
  final confirmed = await showSewlectSheet<bool>(
    context: context,
    useRootNavigator: true,
    builder: (sheet) {
      final theme = sheet.sewlect;
      return SewlectSheet(
        primary: SewlectSheetAction(
          label: confirmLabel,
          danger: danger,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        secondary: SewlectSheetAction(
          label: keepLabel ?? sheet.l10n.adminCancel,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: theme.text.titleSmall,
                textAlign: TextAlign.center,
              ),
            ),
            if (body != null) ...[
              SizedBox(height: theme.spacing.s8),
              Text(
                body,
                style: theme.text.bodyMuted,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      );
    },
  );
  return confirmed ?? false;
}
