import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/presentation/controllers/avatar_editor.dart';
import 'package:sewlect/features/profile/presentation/controllers/avatar_image_factory.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The signed-in person's small avatar. It shows nothing until the account is
/// known, so it never flashes a placeholder.
class AccountAvatarButton extends ConsumerWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(currentAccountProvider).value;
    if (account == null) {
      return const SizedBox.shrink();
    }
    final avatar = account.avatar;
    return SewlectAvatar(
      name: account.displayName ?? account.email,
      semanticLabel: context.l10n.navProfile,
      size: SewlectAvatarSize.small,
      image: avatar == null
          ? null
          : ref.watch(avatarImageFactoryProvider)(avatar, account.id),
      onImageError: avatar == null
          ? null
          : () => unawaited(
              ref
                  .read(avatarEditorProvider.notifier)
                  .imageUnavailable(avatar.updatedAt),
            ),
      onPressed: onPressed,
    );
  }
}
