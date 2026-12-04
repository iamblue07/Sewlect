import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

class MoleculesSection extends StatefulWidget {
  const new({super.key});

  @override
  State<MoleculesSection> createState() => _MoleculesSectionState();
}

class _MoleculesSectionState extends State<MoleculesSection> {
  int _selected = 0;
  bool _liked = true;
  bool _saved = false;
  bool _retrying = false;
  bool _menuOpen = false;
  bool _refined = false;

  static final _items = [
    GlassNavItem(
      label: 'Feed',
      icon: (_) => const SewlectIcon(SewlectIconName.home),
      selectedIcon: (_) =>
          const SewlectIcon(SewlectIconName.home, filled: true),
    ),
    GlassNavItem(
      label: 'Stylist',
      icon: (_) => const GlassNavOrbIcon(),
      selectedIcon: (_) => const GlassNavOrbIcon(),
    ),
    GlassNavItem(
      label: 'Saved',
      icon: (_) => const SewlectIcon(SewlectIconName.bookmark),
      selectedIcon: (_) =>
          const SewlectIcon(SewlectIconName.bookmark, filled: true),
    ),
    GlassNavItem(
      label: 'Profile',
      icon: (_) => const SewlectIcon(SewlectIconName.user),
      selectedIcon: (_) => const SewlectIcon(SewlectIconName.user),
    ),
  ];

  static const List<(SewlectIconName, ProductPhotoFit)> _roles = [
    (SewlectIconName.outerwear, ProductPhotoFit.cover),
    (SewlectIconName.top, ProductPhotoFit.cover),
    (SewlectIconName.bottom, ProductPhotoFit.cover),
    (SewlectIconName.footwear, ProductPhotoFit.contain),
    (SewlectIconName.accessory, ProductPhotoFit.contain),
  ];

  List<Widget> _tiles(BuildContext context, int count) {
    final colors = context.sewlect.colors;
    final palette = [
      colors.mist,
      colors.cyanLight,
      colors.ice,
      colors.azure,
      colors.deepBlue,
    ];
    return [
      for (var index = 0; index < count; index++)
        ProductPhoto(
          image: SwatchImage(color: palette[index % palette.length]),
          fit: _roles[index % _roles.length].$2,
          fallbackIcon: _roles[index % _roles.length].$1,
          fallbackLabel: 'Piece ${index + 1}',
        ),
    ];
  }

  Widget _rail(BuildContext context, {required bool tinted}) {
    final tiles = _tiles(context, 5);
    Widget tile(int index, {String? current}) => RailTile(
      photo: tiles[index],
      priceLabel: '€39',
      semanticLabel: 'Piece ${index + 1}, €39',
      currentLabel: current,
      onPressed: () {},
    );
    return RailRow(
      title: 'Top',
      subtitle: 'Relaxed linen shirt',
      priceLabel: '€39',
      tinted: tinted,
      children: [
        RailBubble(
          label: 'AI',
          semanticLabel: 'Refine with AI',
          onPressed: () {},
        ),
        tile(0, current: 'On look'),
        for (var index = 1; index < 5; index++) tile(index),
      ],
    );
  }

  Widget _menuRail(BuildContext context) {
    final spec = context.sewlect.rail;
    final tiles = _tiles(context, 5);
    Widget tile(int index, {String? current}) => RailTile(
      photo: tiles[index],
      priceLabel: '€39',
      semanticLabel: 'Piece ${index + 1}, €39',
      currentLabel: current,
      onPressed: () {},
    );
    void open() => setState(() => _menuOpen = true);
    void refine() => setState(() => _refined = true);

    return LayoutBuilder(
      builder: (context, constraints) => RailRow(
        title: _menuOpen ? 'Change the top' : 'Top',
        subtitle: _menuOpen ? null : 'Relaxed linen shirt',
        priceLabel: _menuOpen || _refined ? null : '€39',
        trailing: _refined
            ? SewlectChip.removable(
                label: '“Darker”',
                semanticLabel: 'Clear refinement: Darker',
                onPressed: () => setState(() => _refined = false),
              )
            : null,
        tinted: false,
        height: 190,
        onOverscrollAtStart: open,
        children: [
          RailMenuSlot(
            open: _menuOpen,
            panelWidth: spec.panelWidthFor(constraints.maxWidth),
            bubble: RailBubble(
              label: 'AI',
              semanticLabel: 'Refine with AI',
              onPressed: open,
            ),
            panel: RailAiPanel(
              chips: [
                for (final label in const [
                  'More formal',
                  'More casual',
                  'Darker',
                  'Lighter',
                  'Cheaper',
                ])
                  SewlectChip.action(label: label, onPressed: refine),
              ],
              field: const SewlectTextField(label: 'Describe it…'),
              send: RailSendButton(semanticLabel: 'Refine', onPressed: refine),
            ),
          ),
          tile(0, current: 'On look'),
          for (var index = 1; index < 5; index++) tile(index),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;

    Widget card(OutfitGridLayout layout) => GalleryItem(
      label: layout.name,
      child: GlassSurface(
        radius: theme.radii.card,
        padding: EdgeInsets.all(spacing.cardPadding),
        child: OutfitGrid(
          layout: layout,
          tiles: _tiles(context, layout.tileCount),
          tag: HangTag(
            price: 187,
            percent: 88,
            caption: 'match · ${layout.tileCount} pieces',
          ),
        ),
      ),
    );

    return GallerySection(
      title: 'Molecules',
      children: [
        GalleryItem(
          label: 'Glass nav bar',
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: GlassNavBar(
              items: _items,
              selectedIndex: _selected,
              onSelected: (index) => setState(() => _selected = index),
            ),
          ),
        ),
        GalleryItem(
          label: 'Product photo: cover, contain, no label, failed',
          child: SizedBox(
            height: theme.outfitGrid.lowRowHeight,
            child: Row(
              children: [
                const Expanded(
                  child: ProductPhoto(
                    image: SwatchImage(color: Color(0xFFC9DBFF)),
                    fit: ProductPhotoFit.cover,
                    fallbackIcon: SewlectIconName.top,
                  ),
                ),
                SizedBox(width: spacing.s8),
                const Expanded(
                  child: ProductPhoto(
                    image: SwatchImage(color: Color(0xFF6FD3FF)),
                    fit: ProductPhotoFit.contain,
                    fallbackIcon: SewlectIconName.footwear,
                  ),
                ),
                SizedBox(width: spacing.s8),
                const Expanded(
                  child: ProductPhoto(
                    image: null,
                    fit: ProductPhotoFit.cover,
                    fallbackIcon: SewlectIconName.accessory,
                  ),
                ),
                SizedBox(width: spacing.s8),
                const Expanded(
                  child: ProductPhoto(
                    image: FailingImage(),
                    fit: ProductPhotoFit.cover,
                    fallbackIcon: SewlectIconName.top,
                    fallbackLabel: 'Relaxed linen shirt',
                    size: ProductPhotoSize.smallTile,
                  ),
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          label: 'Match ring: 0, 73, 100, on light with a caption',
          child: Container(
            padding: EdgeInsets.all(spacing.s12),
            decoration: BoxDecoration(
              gradient: theme.gradients.acrylic,
              borderRadius: BorderRadius.circular(theme.radii.tile),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const MatchRing(percent: 0),
                const MatchRing(percent: 73),
                const MatchRing(percent: 100),
                Container(
                  padding: EdgeInsets.all(spacing.s8),
                  decoration: BoxDecoration(
                    color: theme.colors.white,
                    borderRadius: BorderRadius.circular(theme.radii.smallTile),
                  ),
                  child: const MatchRing(
                    percent: 64,
                    caption: 'Colour',
                    tone: MatchRingTone.onLight,
                  ),
                ),
              ],
            ),
          ),
        ),
        const GalleryItem(
          label: 'Hang tag: with and without a match',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HangTag(price: 187, percent: 88, caption: 'match · 4 pieces'),
              HangTag(
                price: 1249.5,
                caption: '5 pieces',
                rotation: -2,
                swing: false,
              ),
            ],
          ),
        ),
        const GalleryItem(
          label: 'Horizontal hang tag: with and without a match',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HorizontalHangTag(
                price: 187,
                percent: 88,
                caption: 'match · 4 pieces',
              ),
              SizedBox(height: 12),
              HorizontalHangTag(price: 1249.5, caption: '5 pieces'),
            ],
          ),
        ),
        GalleryItem(
          label: 'Engagement bar, vertical (tap to toggle)',
          child: EngagementBar(
            axis: Axis.vertical,
            liked: _liked,
            saved: _saved,
            likeCount: _liked ? 13 : 12,
            likeLabel: _liked ? 'Unlike' : 'Like',
            saveLabel: _saved ? 'Remove from saved' : 'Save',
            onLike: () => setState(() => _liked = !_liked),
            onSave: () => setState(() => _saved = !_saved),
          ),
        ),
        GalleryItem(
          label: 'Rails: filled, tinted, empty slot; AI bubble, disabled last',
          child: Column(
            children: [
              _rail(context, tinted: false),
              _rail(context, tinted: true),
              const RailRow(
                title: 'Add outerwear',
                tinted: false,
                children: [
                  RailBubble(
                    label: 'AI',
                    semanticLabel: 'Refine with AI',
                    onPressed: null,
                  ),
                  RailEmptyTile(
                    icon: SewlectIconName.outerwear,
                    label: 'Add outerwear',
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          label:
              'Rail AI menu (tap the bubble or pull the rail to open; '
              'a chip refines)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _menuRail(context),
              SizedBox(height: spacing.s8),
              Wrap(
                spacing: spacing.s4,
                children: [
                  SewlectChip.action(
                    label: 'Close menu',
                    onPressed: () => setState(() => _menuOpen = false),
                  ),
                  SewlectChip.action(
                    label: 'Clear refinement',
                    onPressed: () => setState(() => _refined = false),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Rail while refining, and when nothing matched',
          child: Column(
            children: [
              RailRow(
                title: 'Top',
                tinted: false,
                children: [
                  RailBubble(
                    label: 'AI',
                    semanticLabel: 'Refine with AI',
                    onPressed: () {},
                  ),
                  for (
                    var index = 0;
                    index < theme.rail.placeholderCount;
                    index++
                  )
                    RailSkeletonTile(
                      busyLabel: index == 0 ? 'Finding new pieces' : null,
                    ),
                ],
              ),
              RailRow(
                title: 'Top',
                tinted: true,
                children: [
                  RailBubble(
                    label: 'AI',
                    semanticLabel: 'Refine with AI',
                    onPressed: () {},
                  ),
                  const RailMessageTile(
                    message: 'Nothing matched, try other words',
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Sheet (tap to open)',
          child: SewlectButton.secondary(
            label: 'Open sheet',
            onPressed: () => showSewlectSheet<void>(
              context: context,
              builder: (context) => SewlectSheet(
                primary: SewlectSheetAction(
                  label: 'Swap in',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                secondary: SewlectSheetAction(
                  label: 'Remove from outfit',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: theme.sheet.photoHeight,
                      child: _tiles(context, 1).first,
                    ),
                    SizedBox(height: spacing.s12),
                    Text('Relaxed linen shirt', style: theme.text.title),
                    SizedBox(height: spacing.s8),
                    Wrap(
                      spacing: spacing.s8,
                      children: const [
                        SewlectChip.display(label: 'classic'),
                        SewlectChip.display(label: 'minimalist'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GalleryItem(
          label: 'Engagement bar (tap to toggle)',
          child: EngagementBar(
            liked: _liked,
            saved: _saved,
            likeCount: _liked ? 13 : 12,
            likeLabel: _liked ? 'Unlike' : 'Like',
            saveLabel: _saved ? 'Remove from saved' : 'Save',
            onLike: () => setState(() => _liked = !_liked),
            onSave: () => setState(() => _saved = !_saved),
          ),
        ),
        GalleryItem(
          label: 'Engagement bar with share',
          child: EngagementBar(
            liked: _liked,
            saved: _saved,
            likeCount: _liked ? 13 : 12,
            likeLabel: _liked ? 'Unlike' : 'Like',
            saveLabel: _saved ? 'Remove from saved' : 'Save',
            shareLabel: 'Share outfit',
            onLike: () => setState(() => _liked = !_liked),
            onSave: () => setState(() => _saved = !_saved),
            onShare: () {},
          ),
        ),
        GalleryItem(
          label: 'Compact outfit grid: 3, 4 and 5 pieces',
          child: Row(
            children: [
              for (final count in const [3, 4, 5]) ...[
                if (count > 3) SizedBox(width: spacing.s8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: theme.savedTile.aspectRatio,
                    child: CompactOutfitGrid(tiles: _tiles(context, count)),
                  ),
                ),
              ],
            ],
          ),
        ),
        const GalleryItem(
          label: 'Mini hang tag',
          child: MiniHangTag(price: 182),
        ),
        GalleryItem(
          label: 'Saved tiles',
          child: Row(
            children: [
              for (final count in const [3, 5]) ...[
                if (count > 3) SizedBox(width: theme.savedTile.columnGap),
                Expanded(
                  child: SavedTile(
                    photos: _tiles(context, count),
                    price: 182,
                    semanticLabel: 'Outfit, €182',
                    onPressed: () {},
                  ),
                ),
              ],
            ],
          ),
        ),
        GalleryItem(
          label: 'Empty state',
          child: SewlectEmptyState(
            icon: SewlectIconName.bookmark,
            title: 'Nothing saved yet',
            message: 'Save an outfit and it will wait for you here.',
            actionLabel: 'Browse the feed',
            onAction: () {},
          ),
        ),
        GalleryItem(
          label: 'Error state (retry toggles busy)',
          child: SewlectErrorState(
            message:
                'We couldn’t reach Sewlect. Check your connection '
                'and try again.',
            retryLabel: 'Try again',
            busyLabel: 'Loading',
            retrying: _retrying,
            onRetry: () => setState(() => _retrying = !_retrying),
            detailsLabel: 'Details',
            hideDetailsLabel: 'Hide',
            detail: 'Reference 3a445b1f-2e53-4d56-9a4c-19613a7bfbc5',
          ),
        ),
        for (final layout in OutfitGridLayout.values) card(layout),
        GalleryItem(
          label: 'Outfit grid without a tag',
          child: OutfitGrid.untagged(
            layout: OutfitGridLayout.hero4,
            tiles: _tiles(context, 4),
          ),
        ),
        GalleryItem(
          label: 'Progress button',
          child: SewlectButton.progress(
            label: 'Rendering · 42 %',
            value: 0.42,
            onPressed: () {},
          ),
        ),
        const GalleryItem(
          label: 'Try-on frame (hold to compare)',
          child: SizedBox(
            height: 420,
            child: TryonFrame(
              image: SwatchImage(color: Color(0xFF7FA6FF)),
              semanticLabel: 'Try-on',
              compareImage: SwatchImage(color: Color(0xFFC9DBFF)),
              compareSemanticLabel: 'Your photo',
            ),
          ),
        ),
      ],
    );
  }
}
