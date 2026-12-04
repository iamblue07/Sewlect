import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/outfit/data/mappers/garment_role_wire.dart';
import 'package:sewlect/features/outfit/data/mappers/outfit_mapper.dart';
import 'package:sewlect/features/outfit/data/mappers/product_mapper.dart';
import 'package:sewlect/features/outfit/data/mappers/rails_mapper.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_rails.dart';
import 'package:sewlect/features/outfit/domain/models/product_detail.dart';
import 'package:sewlect/features/outfit/domain/models/refine_prompt.dart';
import 'package:sewlect/features/outfit/domain/repositories/outfit_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiOutfitRepository implements OutfitRepository {
  new({
    required this._outfits,
    required this._editing,
    required this._products,
    required this._prompts,
  });

  final OutfitsClient _outfits;
  final OutfitEditingClient _editing;
  final ProductsClient _products;
  final AiPromptClient _prompts;

  @override
  Future<Outfit> getOutfit(String outfitId) async =>
      (await guardApiCall(() => _outfits.getOutfit(outfitId: outfitId)))
          .toDomain();

  @override
  Future<OutfitRails> getRails(String outfitId) async =>
      (await guardApiCall(() => _editing.listRails(outfitId: outfitId)))
          .toDomain();

  @override
  Future<List<Alternative>> itemAlternatives(
    String outfitId,
    String itemId,
  ) async => (await guardApiCall(
    () => _editing.listItemAlternatives(outfitId: outfitId, itemId: itemId),
  )).toDomain();

  @override
  Future<List<Alternative>> slotAlternatives(
    String outfitId,
    GarmentRole role,
  ) async => (await guardApiCall(
    () => _editing.listSlotAlternatives(
      outfitId: outfitId,
      role: ListSlotAlternativesRole.fromJson(role.wire),
    ),
  )).toDomain();

  @override
  Future<List<Alternative>> refine(
    String outfitId,
    String itemId,
    RefinePrompt prompt,
  ) async => (await guardApiCall(
    () => _prompts.refine(
      outfitId: outfitId,
      itemId: itemId,
      body: PromptRefinementRequest(prompt: prompt.value),
    ),
  )).toDomain();

  @override
  Future<List<Alternative>> refineEmptySlot(
    String outfitId,
    GarmentRole role,
    RefinePrompt prompt,
  ) async {
    final slot = switch (role) {
      GarmentRole.outerwear => RefineEmptySlotRole.outerwear,
      GarmentRole.accessory => RefineEmptySlotRole.accessory,
      _ => throw ArgumentError.value(
        role,
        'role',
        'only an outerwear or accessory slot can be empty',
      ),
    };
    return (await guardApiCall(
      () => _prompts.refineEmptySlot(
        outfitId: outfitId,
        role: slot,
        body: PromptRefinementRequest(prompt: prompt.value),
      ),
    )).toDomain();
  }

  @override
  Future<Outfit> swap(String outfitId, String itemId, String productId) async =>
      (await guardApiCall(
        () => _editing.swap(
          outfitId: outfitId,
          itemId: itemId,
          body: ProductSelectionRequest(productId: productId),
        ),
      )).toDomain();

  @override
  Future<Outfit> remove(String outfitId, String itemId) async =>
      (await guardApiCall(
        () => _editing.remove(outfitId: outfitId, itemId: itemId),
      )).toDomain();

  @override
  Future<Outfit> add(
    String outfitId,
    GarmentRole role,
    String productId,
  ) async => (await guardApiCall(
    () => _editing.add(
      outfitId: outfitId,
      role: AddRole.fromJson(role.wire),
      body: ProductSelectionRequest(productId: productId),
    ),
  )).toDomain();

  @override
  Future<ProductDetail> getProduct(String productId) async =>
      (await guardApiCall(() => _products.getProduct(productId: productId)))
          .toDomain();
}
