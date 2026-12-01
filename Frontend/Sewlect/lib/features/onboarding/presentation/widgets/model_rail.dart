import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/onboarding/domain/models/default_model.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/photo_tile.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ModelRail extends StatelessWidget {
  const new({
    required this.models,
    required this.selectedModel,
    required this.ownPhoto,
    required this.ownPhotoSelected,
    required this.onModelSelected,
    required this.onOwnPhotoSelected,
    super.key,
  });

  final List<DefaultModel> models;
  final DefaultModel? selectedModel;
  final Uint8List? ownPhoto;
  final bool ownPhotoSelected;
  final ValueChanged<DefaultModel> onModelSelected;
  final VoidCallback onOwnPhotoSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final rail = theme.rail;
    final l10n = context.l10n;
    final ownPhoto = this.ownPhoto;
    final tiles = <Widget>[
      if (ownPhoto != null)
        PhotoTile(
          image: MemoryImage(ownPhoto),
          selected: ownPhotoSelected,
          semanticLabel: l10n.onboardingOwnPhotoLabel,
          onPressed: onOwnPhotoSelected,
        ),
      for (final (index, model) in models.indexed)
        PhotoTile(
          image: AssetImage(model.imagePath),
          selected: model == selectedModel,
          semanticLabel: l10n.onboardingModelLabel(index + 1, models.length),
          onPressed: () => onModelSelected(model),
        ),
    ];

    return SizedBox(
      height: rail.tileWidth / PhotoTile.aspectRatio + theme.spacing.s8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: tiles.length,
        separatorBuilder: (_, _) => SizedBox(width: rail.tileGap),
        itemBuilder: (_, index) =>
            SizedBox(width: rail.tileWidth, child: tiles[index]),
      ),
    );
  }
}
