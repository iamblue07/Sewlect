import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/gallery_controls.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class GalleryControlsPanel extends StatelessWidget {
  const new({required this.controls, required this.onChanged, super.key});

  final GalleryControls controls;
  final ValueChanged<GalleryControls> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final c = controls;
    final toggles = <(String, bool, GalleryControls Function(bool))>[
      (
        'Enabled',
        c.enabled,
        (v) => (
          enabled: v,
          busy: c.busy,
          selected: c.selected,
          fieldError: c.fieldError,
          reducedMotion: c.reducedMotion,
          blur: c.blur,
        ),
      ),
      (
        'Busy',
        c.busy,
        (v) => (
          enabled: c.enabled,
          busy: v,
          selected: c.selected,
          fieldError: c.fieldError,
          reducedMotion: c.reducedMotion,
          blur: c.blur,
        ),
      ),
      (
        'Selected',
        c.selected,
        (v) => (
          enabled: c.enabled,
          busy: c.busy,
          selected: v,
          fieldError: c.fieldError,
          reducedMotion: c.reducedMotion,
          blur: c.blur,
        ),
      ),
      (
        'Field error',
        c.fieldError,
        (v) => (
          enabled: c.enabled,
          busy: c.busy,
          selected: c.selected,
          fieldError: v,
          reducedMotion: c.reducedMotion,
          blur: c.blur,
        ),
      ),
      (
        'Reduced motion',
        c.reducedMotion,
        (v) => (
          enabled: c.enabled,
          busy: c.busy,
          selected: c.selected,
          fieldError: c.fieldError,
          reducedMotion: v,
          blur: c.blur,
        ),
      ),
      (
        'Blur',
        c.blur,
        (v) => (
          enabled: c.enabled,
          busy: c.busy,
          selected: c.selected,
          fieldError: c.fieldError,
          reducedMotion: c.reducedMotion,
          blur: v,
        ),
      ),
    ];
    return GlassSurface(
      tier: GlassTier.floating,
      radius: theme.radii.panel,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.s12,
        vertical: theme.spacing.s8,
      ),
      child: Wrap(
        spacing: theme.spacing.s4,
        children: [
          for (final (label, value, update) in toggles)
            SewlectChip.selectable(
              label: label,
              selected: value,
              onChanged: (selected) => onChanged(update(selected)),
            ),
        ],
      ),
    );
  }
}
