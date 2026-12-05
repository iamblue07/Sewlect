import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';
import 'package:sewlect/features/auth/presentation/controllers/change_password_controller.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const new({required this.onBack, required this.onDone, super.key});

  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  var _lastInput = ('', '', '');

  @override
  void initState() {
    super.initState();
    for (final controller in [_current, _next, _confirmation]) {
      controller.addListener(_edited);
    }
  }

  void _edited() {
    final input = (_current.text, _next.text, _confirmation.text);
    if (input != _lastInput) {
      _lastInput = input;
      ref.read(changePasswordControllerProvider.notifier).edited();
    }
  }

  @override
  void dispose() {
    for (final controller in [_current, _next, _confirmation]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final changed = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(
          current: _current.text,
          next: _next.text,
          confirmation: _confirmation.text,
        );
    if (changed && mounted) {
      TextInput.finishAutofillContext();
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    final state = ref.watch(changePasswordControllerProvider);
    final saving = state.saving;
    final gap = SizedBox(height: spacing.s8);

    Widget field(
      String label,
      TextEditingController controller, {
      required String? error,
      required String autofillHint,
      TextInputAction action = TextInputAction.next,
    }) => SewlectTextField.password(
      label: label,
      showPasswordLabel: l10n.authShowPassword,
      hidePasswordLabel: l10n.authHidePassword,
      controller: controller,
      error: error,
      enabled: !saving,
      textInputAction: action,
      autofillHints: [autofillHint],
      onSubmitted: action == TextInputAction.done
          ? (_) => unawaited(_submit())
          : null,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectPageHeader(
            title: l10n.settingsChangePassword,
            backLabel: l10n.settingsBack,
            onBack: widget.onBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s12,
                spacing.screenGutter,
                spacing.s16,
              ),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SewlectSectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          field(
                            l10n.settingsCurrentPassword,
                            _current,
                            error: state.currentWrong
                                ? l10n.settingsWrongCurrentPassword
                                : state.currentMissing
                                ? l10n.settingsCurrentPasswordEmpty
                                : null,
                            autofillHint: AutofillHints.password,
                          ),
                          gap,
                          field(
                            l10n.settingsNewPassword,
                            _next,
                            error: switch (state.newIssue) {
                              PasswordIssue.tooShort =>
                                l10n.authPasswordTooShort,
                              PasswordIssue.tooLong => l10n.authPasswordTooLong,
                              null =>
                                state.unchanged
                                    ? l10n.settingsPasswordUnchanged
                                    : null,
                            },
                            autofillHint: AutofillHints.newPassword,
                          ),
                          gap,
                          field(
                            l10n.settingsConfirmPassword,
                            _confirmation,
                            error: state.mismatch
                                ? l10n.settingsPasswordMismatch
                                : null,
                            autofillHint: AutofillHints.newPassword,
                            action: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),
                    if (state.failure case final failure?) ...[
                      SizedBox(height: spacing.s12),
                      Semantics(
                        liveRegion: true,
                        child: SewlectNotice(
                          message: failure.userMessage(l10n),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.screenGutter,
              spacing.s8,
              spacing.screenGutter,
              spacing.s16 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.settingsPasswordWarning,
                  style: context.sewlect.text.labelMuted,
                  textAlign: TextAlign.center,
                ),
                gap,
                SewlectButton.primary(
                  label: l10n.settingsChangePassword,
                  busy: saving,
                  busyLabel: l10n.settingsChangingPassword,
                  expand: true,
                  onPressed: () => unawaited(_submit()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
