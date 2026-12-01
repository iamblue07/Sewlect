import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class MoleculesSection extends StatefulWidget {
  const new({super.key});

  @override
  State<MoleculesSection> createState() => _MoleculesSectionState();
}

class _MoleculesSectionState extends State<MoleculesSection> {
  int _selected = 0;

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

  @override
  Widget build(BuildContext context) {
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
      ],
    );
  }
}
