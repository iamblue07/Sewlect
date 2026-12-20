import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/platform/app_version.dart';
import 'package:sewlect/features/auth/presentation/controllers/auth_controller.dart';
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

class _SignedInCard extends StatelessWidget {
  const new({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;

    return SewlectSectionCard(
      child: Row(
        children: [
          SewlectAvatar(name: email, semanticLabel: email),
          SizedBox(width: theme.spacing.s16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsSignedInAs, style: theme.text.labelMuted),
                Text(
                  email,
                  style: theme.text.bodyLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutBlock extends StatelessWidget {
  const new({required this.version});

  final String? version;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final version = this.version;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SewlectMark(size: theme.brand.aboutMarkSize),
        SizedBox(height: theme.spacing.s8),
        Text(
          context.l10n.settingsAppName,
          style: theme.text.titleSmall,
          textAlign: TextAlign.center,
        ),
        if (version != null)
          Text(
            context.l10n.settingsVersion(version),
            style: theme.text.labelMuted,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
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
    await ref.read(authControllerProvider.notifier).signOut();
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
                  if (widget.email case final email?) ...[
                    _SignedInCard(email: email),
                    SizedBox(height: spacing.s16),
                  ],
                  SewlectSectionCard(
                    title: l10n.settingsSecuritySection,
                    child: SewlectListRow(
                      label: l10n.settingsChangePassword,
                      leading: SewlectIconName.lock,
                      onPressed: widget.onChangePassword,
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
                  SizedBox(height: spacing.s24),
                  SewlectButton.secondary(
                    label: l10n.settingsSignOut,
                    icon: SewlectIconName.logOut,
                    expand: true,
                    busy: _signingOut,
                    busyLabel: l10n.settingsSigningOut,
                    onPressed: _signingOut
                        ? null
                        : () => unawaited(_confirmSignOut()),
                  ),
                  SizedBox(height: spacing.s32),
                  _AboutBlock(version: version),
                  SizedBox(height: spacing.s32),
                  // Deleting is the rarest and least reversible action, so it
                  // sits last and quiet, apart from the everyday ones above.
                  Text(
                    l10n.settingsDeleteHint,
                    style: theme.text.labelMuted,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s4),
                  Center(
                    child: SewlectButton.text(
                      label: l10n.settingsDeleteAccount,
                      icon: SewlectIconName.trash,
                      size: SewlectButtonSize.compact,
                      onPressed: _confirmDeletion,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
