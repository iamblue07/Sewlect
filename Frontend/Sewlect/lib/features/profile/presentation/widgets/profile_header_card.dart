import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/models/account.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ProfileHeaderCard extends ConsumerWidget {
  const new({required this.onOpenSettings, required this.onAddName, super.key});

  final VoidCallback onOpenSettings;
  final VoidCallback onAddName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.sewlect.spacing;
    final l10n = context.l10n;
    final account = ref.watch(currentAccountProvider);
    final profile = ref.watch(currentProfileProvider).value;

    return SewlectSectionCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: switch (account) {
              AsyncValue(value: final Account loaded) => _Identity(
                account: loaded,
                name: profile?.displayName ?? loaded.displayName,
                onAddName: onAddName,
              ),
              AsyncValue(:final error?) => FailureErrorState(
                error: error,
                retrying: account.isLoading,
                onRetry: () => ref.invalidate(currentAccountProvider),
                compact: true,
              ),
              _ => const _IdentitySkeleton(),
            },
          ),
          SizedBox(width: spacing.s8),
          SewlectIconButton.glass(
            icon: SewlectIconName.more,
            semanticLabel: l10n.profileSettings,
            onPressed: onOpenSettings,
          ),
        ],
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const new({
    required this.account,
    required this.name,
    required this.onAddName,
  });

  final Account account;
  final String? name;
  final VoidCallback onAddName;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final name = this.name;

    return Row(
      children: [
        SewlectAvatar(
          name: name ?? account.email,
          semanticLabel: l10n.profileAvatarLabel,
          size: SewlectAvatarSize.large,
        ),
        SizedBox(width: spacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (name != null)
                Text(
                  name,
                  style: theme.text.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
              else
                SewlectButton.text(
                  label: l10n.profileAddName,
                  size: SewlectButtonSize.compact,
                  flush: true,
                  onPressed: onAddName,
                ),
              SizedBox(height: spacing.s4),
              Text(
                account.email,
                style: theme.text.bodyMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                l10n.profileMemberSince(
                  DateFormat.yMMMM().format(account.createdAt.toLocal()),
                ),
                style: theme.text.labelMuted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IdentitySkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    return Row(
      children: [
        SewlectSkeleton.circle(size: theme.profile.avatarLarge),
        SizedBox(width: theme.spacing.s12),
        Expanded(child: SewlectSkeleton.text(style: theme.text.body, lines: 3)),
      ],
    );
  }
}
