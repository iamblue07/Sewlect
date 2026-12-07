import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitItemPhoto extends StatelessWidget {
  const new({
    required this.outfitId,
    required this.item,
    required this.imageFactory,
    super.key,
  });

  final String outfitId;
  final OutfitItem item;
  final ProductImageFactory imageFactory;

  @override
  Widget build(BuildContext context) {
    final role = item.role;
    final photo = ProductPhoto(
      image: switch (item.imageUrl) {
        final url? => imageFactory(url, item.productId),
        null => null,
      },
      fit: ProductPhotoFit.contain,
      fallbackIcon: switch (role) {
        GarmentRole.outerwear => SewlectIconName.outerwear,
        GarmentRole.top => SewlectIconName.top,
        GarmentRole.fullBody => SewlectIconName.fullBody,
        GarmentRole.bottom => SewlectIconName.bottom,
        GarmentRole.footwear => SewlectIconName.footwear,
        GarmentRole.accessory => SewlectIconName.accessory,
      },
      fallbackLabel: item.productName ?? context.l10n.feedImageUnavailable,
    );
    return OutfitPhotoHero(
      outfitId: outfitId,
      itemId: item.itemId,
      child: photo,
    );
  }
}
