import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/platform/app_version.dart';
import 'package:sewlect/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:sewlect/features/auth/presentation/widgets/delete_account_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const new({
    required this.email,
    required this.onBack,
    required this.onChangePassword,
    this.onOpenAdmin,
    super.key,
  });

  final String? email;
  final VoidCallback onBack;
  final VoidCallback onChangePassword;

  /// Given only to an admin, so the row never shows for anyone else.
  final VoidCallback? onOpenAdmin;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  var _signingOut = false;

  Future<void> _confirmSignOut() async {
    final l10n = context.l10n;
    final confirmed = await showSewlectSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (sheet) => SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.settingsSignOut,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        secondary: SewlectSheetAction(
          label: l10n.settingsCancel,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        child: Text(
          l10n.settingsSignOutTitle,
          style: sheet.sewlect.text.titleSmall,
          textAlign: TextAlign.center,
        ),
      ),
    );
    if (!(confirmed ?? false) || !mounted) {
      return;
    }
    setState(() => _signingOut = true);
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) {
      setState(() => _signingOut = false);
    }
  }

  void _confirmDeletion() => unawaited(
    showSewlectSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const DeleteAccountSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final version = ref.watch(appVersionProvider).value;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectPageHeader(
            title: l10n.settingsTitle,
            backLabel: l10n.settingsBack,
            onBack: widget.onBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                spacing.screenGutter,
                spacing.s12,
                spacing.screenGutter,
                spacing.s16 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SewlectSectionCard(
                    title: l10n.settingsAccount,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.email case final email?) ...[
                          SewlectListRow(
                            label: l10n.authEmailLabel,
                            value: email,
                            trailing: SewlectListRowTrailing.none,
                          ),
                          const StitchSeam(),
                        ],
                        SewlectListRow(
                          label: l10n.settingsChangePassword,
                          leading: SewlectIconName.lock,
                          onPressed: widget.onChangePassword,
                        ),
                        const StitchSeam(),
                        SewlectListRow(
                          label: l10n.settingsSignOut,
                          leading: SewlectIconName.logOut,
                          trailing: SewlectListRowTrailing.none,
                          enabled: !_signingOut,
                          onPressed: () => unawaited(_confirmSignOut()),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onOpenAdmin case final openAdmin?) ...[
                    SizedBox(height: spacing.s16),
                    SewlectSectionCard(
                      title: l10n.settingsAdminSection,
                      child: SewlectListRow(
                        label: l10n.settingsAdminConsole,
                        leading: SewlectIconName.spark,
                        onPressed: openAdmin,
                      ),
                    ),
                  ],
                  SizedBox(height: spacing.s32),
                  SewlectListRow(
                    label: l10n.settingsDeleteAccount,
                    leading: SewlectIconName.trash,
                    tone: SewlectListRowTone.danger,
                    onPressed: _confirmDeletion,
                  ),
                  if (version != null) ...[
                    SizedBox(height: spacing.s32),
                    Text(
                      l10n.settingsVersion(version),
                      style: theme.text.labelMuted,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
