import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/profile_section.dart';
import 'package:sewlect/features/profile/presentation/controllers/body_photos.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/widgets/body_photos_card.dart';
import 'package:sewlect/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:sewlect/features/profile/presentation/widgets/profile_row_cards.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const new({
    required this.selected,
    required this.tryons,
    required this.onOpenStylistChats,
    required this.onOpenSettings,
    required this.onEdit,
    required this.onCropAvatar,
    super.key,
  });

  final bool selected;
  final Widget tryons;
  final VoidCallback onOpenStylistChats;
  final VoidCallback onOpenSettings;
  final ValueChanged<ProfileSection> onEdit;
  final ValueChanged<Uint8List> onCropAvatar;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  void didUpdateWidget(ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    }
  }

  void _refresh() {
    if (!mounted) {
      return;
    }
    unawaited(ref.read(currentAccountProvider.notifier).refresh());
    unawaited(ref.read(currentProfileProvider.notifier).refresh());
    unawaited(ref.read(bodyPhotosProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final gap = SizedBox(height: spacing.s16);

    return SafeArea(
      bottom: false,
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
            ProfileHeaderCard(
              onOpenSettings: widget.onOpenSettings,
              onAddName: () => widget.onEdit(ProfileSection.details),
              onCropAvatar: widget.onCropAvatar,
            ),
            gap,
            widget.tryons,
            gap,
            const BodyPhotosCard(),
            gap,
            ProfileDetailsCard(onEdit: widget.onEdit),
            gap,
            ProfilePreferencesCard(onEdit: widget.onEdit),
            gap,
            SewlectSectionCard(
              child: SewlectListRow(
                label: context.l10n.profileStylistChats,
                leading: SewlectIconName.history,
                onPressed: widget.onOpenStylistChats,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
