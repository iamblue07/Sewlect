import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

class AccountSection extends StatelessWidget {
  const new({super.key});

  static const _swatch = SwatchImage(color: Color(0xFFC9DBFF));

  void _nothing() {}

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final tileWidth = theme.profile.imageTileWidth;
    return GallerySection(
      title: 'Account',
      children: [
        GalleryItem(
          label: 'Page header',
          child: SewlectPageHeader(
            title: 'Settings',
            backLabel: 'Back',
            onBack: _nothing,
          ),
        ),
        GalleryItem(
          label: 'Avatar: small, medium, large',
          child: Row(
            children: [
              for (final size in SewlectAvatarSize.values) ...[
                SewlectAvatar(
                  name: 'Jane',
                  semanticLabel: 'Your avatar',
                  size: size,
                ),
                SizedBox(width: spacing.s12),
              ],
            ],
          ),
        ),
        GalleryItem(
          label: 'Avatar: initial, picture, busy, edit badge, small picture',
          child: Wrap(
            spacing: spacing.s16,
            runSpacing: spacing.s12,
            children: [
              const SewlectAvatar(
                name: 'Jane',
                semanticLabel: 'Initial',
                size: SewlectAvatarSize.large,
              ),
              const SewlectAvatar(
                name: 'Jane',
                semanticLabel: 'Picture',
                size: SewlectAvatarSize.large,
                image: _swatch,
              ),
              const SewlectAvatar(
                name: 'Jane',
                semanticLabel: 'Busy',
                size: SewlectAvatarSize.large,
                image: _swatch,
                busy: true,
                busyLabel: 'Updating',
              ),
              SewlectAvatar(
                name: 'Jane',
                semanticLabel: 'Editable',
                size: SewlectAvatarSize.large,
                image: _swatch,
                showEditBadge: true,
                onPressed: _nothing,
              ),
              SewlectAvatar(
                name: 'Jane',
                semanticLabel: 'Small',
                image: _swatch,
                onPressed: _nothing,
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Section card with list rows',
          child: SewlectSectionCard(
            title: 'Preferences',
            subtitle: 'Used for your feed',
            trailing: SewlectButton.text(
              label: 'See all',
              size: SewlectButtonSize.compact,
              onPressed: _nothing,
            ),
            child: Column(
              children: [
                SewlectListRow(
                  label: 'Budget per outfit',
                  value: '€ 150',
                  onPressed: _nothing,
                ),
                const StitchSeam(),
                SewlectListRow(
                  label: 'Catalog',
                  value: 'Women',
                  trailing: SewlectListRowTrailing.lock,
                  trailingSemanticLabel: 'Locked',
                  onPressed: _nothing,
                ),
                const StitchSeam(),
                SewlectListRow(
                  label: 'Stylist chats',
                  leading: SewlectIconName.history,
                  onPressed: _nothing,
                ),
                const StitchSeam(),
                SewlectListRow(
                  label: 'Sign out',
                  leading: SewlectIconName.logOut,
                  trailing: SewlectListRowTrailing.none,
                  onPressed: _nothing,
                ),
                const StitchSeam(),
                SewlectListRow(
                  label: 'Disabled row',
                  enabled: false,
                  onPressed: _nothing,
                ),
                SizedBox(height: spacing.s8),
                SewlectListRow(
                  label: 'Delete account',
                  tone: SewlectListRowTone.danger,
                  onPressed: _nothing,
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          label: 'Photo slots: filled, uploading, empty',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SewlectPhotoSlot(
                  title: 'Front',
                  caption: 'Used for try-on',
                  semanticLabel: 'Front photo',
                  image: _swatch,
                  onPressed: _nothing,
                ),
              ),
              SizedBox(width: spacing.s12),
              Expanded(
                child: SewlectPhotoSlot(
                  title: 'Front',
                  caption: 'Uploading',
                  semanticLabel: 'Front photo',
                  image: _swatch,
                  busy: true,
                  busyLabel: 'Uploading photo',
                  onPressed: _nothing,
                ),
              ),
              SizedBox(width: spacing.s12),
              Expanded(
                child: SewlectPhotoSlot(
                  title: 'Back',
                  caption: 'Add a back photo',
                  semanticLabel: 'Back photo',
                  onPressed: _nothing,
                ),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Image tiles: loaded and skeleton',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: tileWidth,
                child: SewlectImageTile(
                  image: _swatch,
                  caption: '12 Nov',
                  semanticLabel: 'Try-on from 12 November',
                  onPressed: _nothing,
                ),
              ),
              SizedBox(width: theme.profile.imageTileGap),
              SizedBox(
                width: tileWidth,
                child: const SewlectImageTile.skeleton(),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Danger button',
          child: SewlectButton.danger(
            label: 'Delete account',
            onPressed: _nothing,
          ),
        ),
        GalleryItem(
          label: 'Compact error state',
          child: SewlectErrorState(
            message: 'Check your connection and try again.',
            retryLabel: 'Try again',
            onRetry: _nothing,
            compact: true,
          ),
        ),
      ],
    );
  }
}
