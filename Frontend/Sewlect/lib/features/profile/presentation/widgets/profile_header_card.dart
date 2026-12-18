import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/account_role.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect/features/profile/domain/models/account.dart';
import 'package:sewlect/features/profile/presentation/controllers/avatar_editor.dart';
import 'package:sewlect/features/profile/presentation/controllers/avatar_image_factory.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/widgets/avatar_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ProfileHeaderCard extends ConsumerWidget {
  const new({
    required this.onOpenSettings,
    required this.onAddName,
    required this.onCropAvatar,
    super.key,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onAddName;
  final ValueChanged<Uint8List> onCropAvatar;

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
                onCropAvatar: onCropAvatar,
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

class _Identity extends ConsumerWidget {
  const new({
    required this.account,
    required this.name,
    required this.onAddName,
    required this.onCropAvatar,
  });

  final Account account;
  final String? name;
  final VoidCallback onAddName;
  final ValueChanged<Uint8List> onCropAvatar;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final choice = await showAvatarSheet(
      context,
      hasPicture: account.avatar != null,
    );
    final editor = ref.read(avatarEditorProvider.notifier);
    switch (choice) {
      case null:
        return;
      case AvatarChoice.remove:
        await editor.remove();
      case AvatarChoice.camera || AvatarChoice.gallery:
        final photo = await editor.pick(
          choice == AvatarChoice.camera
              ? PhotoSource.camera
              : PhotoSource.gallery,
        );
        if (photo != null) {
          onCropAvatar(photo);
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final name = this.name;
    final avatar = account.avatar;
    final editor = ref.read(avatarEditorProvider.notifier);

    return Row(
      children: [
        SewlectAvatar(
          name: name ?? account.email,
          semanticLabel: l10n.avatarEditLabel,
          size: SewlectAvatarSize.large,
          image: avatar == null
              ? null
              : ref.watch(avatarImageFactoryProvider)(avatar, account.id),
          busy: ref.watch(avatarEditorProvider),
          busyLabel: l10n.avatarUpdating,
          showEditBadge: true,
          onImageError: avatar == null
              ? null
              : () => unawaited(editor.imageUnavailable(avatar.updatedAt)),
          onPressed: () => unawaited(_change(context, ref)),
        ),
        SizedBox(width: spacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: name != null
                        ? Text(
                            name,
                            style: theme.text.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          )
                        : SewlectButton.text(
                            label: l10n.profileAddName,
                            size: SewlectButtonSize.compact,
                            flush: true,
                            onPressed: onAddName,
                          ),
                  ),
                  if (account.role == AccountRole.premium) ...[
                    SizedBox(width: spacing.s8),
                    SewlectChip.display(
                      key: const ValueKey('profile-premium-tag'),
                      label: l10n.profilePremiumTag,
                      selected: true,
                    ),
                  ],
                ],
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
