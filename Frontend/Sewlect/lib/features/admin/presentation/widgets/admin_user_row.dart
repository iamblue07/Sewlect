import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/join_parts.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/enums/admin_user_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/presentation/widgets/middle_ellipsis_text.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// One account: who it is, what it did, and its role. The role of an admin, or
/// of the person looking, can't be changed from here.
class AdminUserRow extends StatelessWidget {
  const new({
    required this.user,
    required this.isSelf,
    required this.changing,
    required this.onChange,
    super.key,
  });

  final AdminUser user;
  final bool isSelf;
  final bool changing;

  /// Asks for the other role: true for Premium, false for standard.
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final readOnly = !user.role.changeable || isSelf;
    final date = DateFormat.yMMMd();
    final meta = joinParts(l10n, [
      l10n.adminUsersJoined(date.format(user.createdAt.toLocal())),
      l10n.adminUsersTryons(user.completedTryons),
      // Only a standard account has a free render to use.
      if (user.role == AdminUserRole.standard)
        if (user.freeTryonUsed)
          l10n.adminUsersFreeUsed
        else
          l10n.adminUsersFreeAvailable,
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SewlectAvatar(
              name: user.displayName ?? user.email,
              semanticLabel: user.email,
              size: SewlectAvatarSize.small,
            ),
            SizedBox(width: spacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MiddleEllipsisText(user.email, style: theme.text.bodyLarge),
                  SizedBox(height: spacing.s4),
                  Text(meta, style: theme.text.labelMuted),
                ],
              ),
            ),
            if (readOnly) ...[
              SizedBox(width: spacing.s8),
              Text(l10n.adminUsersAdminTag, style: theme.text.labelStrongMuted),
            ],
          ],
        ),
        if (!readOnly) ...[
          SizedBox(height: spacing.s8),
          if (changing)
            SewlectProgressBar(
              value: null,
              semanticLabel: l10n.adminUsersChanging,
            )
          else
            SewlectSegmentedControl(
              segments: [l10n.adminUsersStandard, l10n.adminUsersPremium],
              selectedIndex: user.role == AdminUserRole.premium ? 1 : 0,
              onChanged: (index) {
                final premium = index == 1;
                if (premium != (user.role == AdminUserRole.premium)) {
                  onChange(premium);
                }
              },
            ),
        ],
      ],
    );
  }
}
