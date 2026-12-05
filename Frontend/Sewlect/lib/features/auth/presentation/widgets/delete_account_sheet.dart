import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/auth/presentation/controllers/delete_account_controller.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class DeleteAccountSheet extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _password = TextEditingController();
  var _typed = false;

  @override
  void initState() {
    super.initState();
    var previous = '';
    _password.addListener(() {
      final text = _password.text;
      if (text == previous) {
        return;
      }
      previous = text;
      setState(() => _typed = text.isNotEmpty);
      ref.read(deleteAccountControllerProvider.notifier).edited();
    });
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final deleted = await ref
        .read(deleteAccountControllerProvider.notifier)
        .delete(_password.text);
    if (deleted && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final state = ref.watch(deleteAccountControllerProvider);
    final deleting = state.deleting;

    return PopScope(
      canPop: !deleting,
      child: SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.settingsDeleteAccount,
          danger: true,
          busy: deleting,
          busyLabel: l10n.settingsDeleting,
          onPressed: _typed ? () => unawaited(_delete()) : null,
        ),
        secondary: SewlectSheetAction(
          label: l10n.settingsCancel,
          onPressed: deleting ? null : () => Navigator.of(context).pop(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.settingsDeleteTitle,
                style: theme.text.titleSmall,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: spacing.s8),
            Text(
              l10n.settingsDeleteBody,
              style: theme.text.bodyMuted,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.s16),
            SewlectTextField.password(
              label: l10n.authPasswordLabel,
              showPasswordLabel: l10n.authShowPassword,
              hidePasswordLabel: l10n.authHidePassword,
              controller: _password,
              error: state.wrongPassword ? l10n.settingsWrongPassword : null,
              enabled: !deleting,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => unawaited(_delete()),
            ),
            if (state.failure case final failure?) ...[
              SizedBox(height: spacing.s8),
              Semantics(
                liveRegion: true,
                child: SewlectNotice(message: failure.userMessage(l10n)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
