import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/gallery_controls.dart';
import 'package:sewlect_gallery/sections/account_section.dart';
import 'package:sewlect_gallery/sections/atoms_section.dart';
import 'package:sewlect_gallery/sections/brand_section.dart';
import 'package:sewlect_gallery/sections/foundations_section.dart';
import 'package:sewlect_gallery/sections/look_section.dart';
import 'package:sewlect_gallery/sections/materials_section.dart';
import 'package:sewlect_gallery/sections/molecules_section.dart';
import 'package:sewlect_gallery/sections/search_section.dart';
import 'package:sewlect_gallery/sections/stylist_section.dart';
import 'package:sewlect_gallery/widgets/gallery_controls_panel.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class GalleryPage extends StatefulWidget {
  const new({
    required this.controls,
    required this.onControlsChanged,
    super.key,
  });

  final GalleryControls controls;
  final ValueChanged<GalleryControls> onControlsChanged;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final GlobalKey _panelKey = GlobalKey();
  double _panelHeight = 0;

  void _measurePanel(Duration _) {
    final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.size.height != _panelHeight) {
      setState(() => _panelHeight = box.size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measurePanel);
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              spacing.screenGutter,
              padding.top + _panelHeight + spacing.s16,
              spacing.screenGutter,
              padding.bottom + spacing.s32,
            ),
            children: [
              const SewlectWordmark(),
              SizedBox(height: spacing.s16),
              const FoundationsSection(),
              const MaterialsSection(),
              const BrandSection(),
              AtomsSection(controls: widget.controls),
              const MoleculesSection(),
              const LookSection(),
              const StylistSection(),
              const SearchSection(),
              const AccountSection(),
            ],
          ),
          Positioned(
            left: spacing.s8,
            right: spacing.s8,
            top: padding.top + spacing.s8,
            child: GalleryControlsPanel(
              key: _panelKey,
              controls: widget.controls,
              onChanged: widget.onControlsChanged,
            ),
          ),
        ],
      ),
    );
  }
}
