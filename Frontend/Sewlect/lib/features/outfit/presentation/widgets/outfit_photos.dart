import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/presentation/widgets/outfit_photo_hero.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_image.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitPhotos extends StatelessWidget {
  const new({required this.outfit, required this.onOpenPiece, super.key});

  final Outfit outfit;
  final ValueChanged<OutfitItem> onOpenPiece;

  static OutfitGridLayout layoutFor(int pieces) => switch (pieces) {
    <= 3 => OutfitGridLayout.hero3,
    4 => OutfitGridLayout.hero4,
    _ => OutfitGridLayout.cascade5,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final items = outfit.itemsHeadToToe;
    return OutfitGrid.untagged(
      layout: layoutFor(items.length),
      tiles: [
        for (final item in items)
          SewlectPressable(
            key: ValueKey(item.itemId),
            onPressed: () => onOpenPiece(item),
            outline: RoundedRectOutline(theme.radii.tile),
            label:
                '${item.productName ?? l10n.outfitUnnamedPiece}, '
                '${SewlectPrice.format(item.basePrice)}',
            child: OutfitPhotoHero(
              outfitId: outfit.outfitId,
              itemId: item.itemId,
              child: PieceImage(
                role: item.role,
                productId: item.productId,
                imageUrl: item.imageUrl,
                name: item.productName,
              ),
            ),
          ),
      ],
    );
  }
}
