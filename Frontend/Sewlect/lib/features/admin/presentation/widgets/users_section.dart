import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/admin/domain/models/admin_user.dart';
import 'package:sewlect/features/admin/presentation/controllers/admin_users_controller.dart';
import 'package:sewlect/features/admin/presentation/state/admin_users_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_confirm.dart';
import 'package:sewlect/features/admin/presentation/widgets/admin_user_row.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// Finds accounts by the start of their email and grants or removes Premium.
class UsersSection extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UsersSection> createState() => _UsersSectionState();
}

class _UsersSectionState extends ConsumerState<UsersSection> {
  final TextEditingController _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(_onTyped);
  }

  @override
  void dispose() {
    _query
      ..removeListener(_onTyped)
      ..dispose();
    super.dispose();
  }

  void _onTyped() =>
      ref.read(adminUsersControllerProvider.notifier).search(_query.text);

  Future<void> _change(AdminUser user, {required bool premium}) async {
    final l10n = context.l10n;
    final confirmed = await confirmAdminAction(
      context,
      title: premium
          ? l10n.adminUsersMakePremiumTitle(user.email)
          : l10n.adminUsersRemovePremiumTitle(user.email),
      body: premium
          ? l10n.adminUsersMakePremiumBody
          : l10n.adminUsersRemovePremiumBody,
      confirmLabel: premium
          ? l10n.adminUsersMakePremium
          : l10n.adminUsersRemovePremium,
      danger: !premium,
    );
    if (confirmed && mounted) {
      await ref
          .read(adminUsersControllerProvider.notifier)
          .setPremium(user, premium: premium);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final users = ref.watch(adminUsersControllerProvider);
    final selfId = ref.watch(currentAccountProvider.select((a) => a.value?.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _query,
          builder: (context, _) => SewlectTextField(
            label: l10n.adminUsersSearch,
            hint: l10n.adminUsersSearchHint,
            controller: _query,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.search,
            leadingIcon: SewlectIconName.search,
            trailing: _query.text.isEmpty
                ? null
                : SewlectIconButton.plain(
                    icon: SewlectIconName.close,
                    semanticLabel: l10n.adminUsersSearchClear,
                    onPressed: _query.clear,
                  ),
          ),
        ),
        SizedBox(height: spacing.s12),
        switch (users) {
          AsyncValue(:final value?) => _results(
            context,
            value,
            selfId: selfId,
            searching: value.searching,
          ),
          AsyncValue(:final error?) => FailureErrorState(
            error: error,
            retrying: users.isLoading,
            onRetry: () => ref.invalidate(adminUsersControllerProvider),
            compact: true,
          ),
          _ => SewlectProgressBar(
            value: null,
            semanticLabel: l10n.adminLoading,
          ),
        },
      ],
    );
  }

  Widget _results(
    BuildContext context,
    AdminUsersState state, {
    required String? selfId,
    required bool searching,
  }) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final controller = ref.read(adminUsersControllerProvider.notifier);
    final users = state.users;

    if (users.items.isEmpty) {
      return Semantics(
        liveRegion: true,
        child: Text(
          state.query.isEmpty
              ? l10n.adminUsersNone
              : l10n.adminUsersEmpty(state.query),
          style: theme.text.bodyMuted,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searching)
          SewlectProgressBar(value: null, semanticLabel: l10n.adminLoading)
        else
          Text(
            l10n.adminUsersCount(users.totalCount),
            style: theme.text.labelMuted,
          ),
        SizedBox(height: spacing.s12),
        for (final (index, user) in users.items.indexed) ...[
          if (index > 0) ...[
            SizedBox(height: spacing.s12),
            const StitchSeam(),
            SizedBox(height: spacing.s12),
          ],
          AdminUserRow(
            key: ValueKey(user.id),
            user: user,
            isSelf: user.id == selfId,
            changing: state.changing.contains(user.id),
            onChange: (premium) => unawaited(_change(user, premium: premium)),
          ),
        ],
        if (users.hasMore) ...[
          SizedBox(height: spacing.s12),
          SewlectButton.text(
            label: users.loadingMore
                ? l10n.adminLoading
                : l10n.adminUsersShowMore,
            expand: true,
            onPressed: users.loadingMore
                ? null
                : () => unawaited(controller.retryLoadMore()),
          ),
        ],
      ],
    );
  }
}
