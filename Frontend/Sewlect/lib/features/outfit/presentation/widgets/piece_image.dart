import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/images/product_image_factory.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/presentation/widgets/garment_role_presentation.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class PieceImage extends ConsumerWidget {
  const new({
    required this.role,
    required this.productId,
    required this.imageUrl,
    required this.name,
    this.size = ProductPhotoSize.tile,
    super.key,
  });

  final GarmentRole role;
  final String productId;
  final Uri? imageUrl;
  final String? name;
  final ProductPhotoSize size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageFactory = ref.watch(productImageFactoryProvider);
    final url = imageUrl;
    return ProductPhoto(
      image: url == null ? null : imageFactory(url, productId),
      fit: ProductPhotoFit.contain,
      size: size,
      fallbackIcon: role.icon,
      fallbackLabel: name ?? context.l10n.feedImageUnavailable,
    );
  }
}
