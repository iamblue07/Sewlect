import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_rails.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';
import 'package:sewlect/features/outfit/domain/models/refine_prompt.dart';

abstract interface class OutfitRepository {
  Future<Outfit> getOutfit(String outfitId);

  Future<OutfitRails> getRails(String outfitId);

  Future<List<Alternative>> itemAlternatives(String outfitId, String itemId);

  Future<List<Alternative>> slotAlternatives(String outfitId, GarmentRole role);

  Future<List<Alternative>> refine(
    String outfitId,
    String itemId,
    RefinePrompt prompt,
  );

  Future<List<Alternative>> refineEmptySlot(
    String outfitId,
    GarmentRole role,
    RefinePrompt prompt,
  );

  Future<Outfit> swap(String outfitId, String itemId, String productId);

  Future<Outfit> remove(String outfitId, String itemId);

  Future<Outfit> add(String outfitId, GarmentRole role, String productId);

  Future<ProductDetail> getProduct(String productId);
}
