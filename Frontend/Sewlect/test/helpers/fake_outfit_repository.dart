import 'package:sewlect/features/outfit/outfit.dart';

import 'outfit_fixtures.dart';

final class FakeOutfitRepository implements OutfitRepository {
  Future<Outfit> Function(String outfitId)? getOutfitHandler;
  Future<OutfitRails> Function(String outfitId)? railsHandler;
  Future<List<Alternative>> Function(String outfitId, String itemId)?
  itemAlternativesHandler;
  Future<List<Alternative>> Function(String outfitId, GarmentRole role)?
  slotAlternativesHandler;
  Future<List<Alternative>> Function(
    String outfitId,
    String itemId,
    RefinePrompt prompt,
  )?
  refineHandler;
  Future<List<Alternative>> Function(
    String outfitId,
    GarmentRole role,
    RefinePrompt prompt,
  )?
  refineEmptySlotHandler;
  Future<Outfit> Function(String outfitId, String itemId, String productId)?
  swapHandler;
  Future<Outfit> Function(String outfitId, String itemId)? removeHandler;
  Future<Outfit> Function(String outfitId, GarmentRole role, String productId)?
  addHandler;
  Future<ProductDetail> Function(String productId)? productHandler;

  final List<String> calls = [];

  @override
  Future<Outfit> getOutfit(String outfitId) {
    calls.add('getOutfit:$outfitId');
    return switch (getOutfitHandler) {
      final handler? => handler(outfitId),
      null => Future.value(testOutfit(outfitId, roles: fourPieces)),
    };
  }

  @override
  Future<OutfitRails> getRails(String outfitId) {
    calls.add('getRails:$outfitId');
    return switch (railsHandler) {
      final handler? => handler(outfitId),
      null => Future.value(testRails(outfitId, roles: fourPieces)),
    };
  }

  @override
  Future<List<Alternative>> itemAlternatives(String outfitId, String itemId) {
    calls.add('itemAlternatives:$outfitId:$itemId');
    return switch (itemAlternativesHandler) {
      final handler? => handler(outfitId, itemId),
      null => Future.value(testAlternatives(20, prefix: 'more')),
    };
  }

  @override
  Future<List<Alternative>> slotAlternatives(
    String outfitId,
    GarmentRole role,
  ) {
    calls.add('slotAlternatives:$outfitId:${role.name}');
    return switch (slotAlternativesHandler) {
      final handler? => handler(outfitId, role),
      null => Future.value(testAlternatives(20, prefix: 'more')),
    };
  }

  @override
  Future<List<Alternative>> refine(
    String outfitId,
    String itemId,
    RefinePrompt prompt,
  ) {
    calls.add('refine:$outfitId:$itemId:${prompt.value}');
    return switch (refineHandler) {
      final handler? => handler(outfitId, itemId, prompt),
      null => Future.value(testAlternatives(6, prefix: 'refined')),
    };
  }

  @override
  Future<List<Alternative>> refineEmptySlot(
    String outfitId,
    GarmentRole role,
    RefinePrompt prompt,
  ) {
    calls.add('refineEmptySlot:$outfitId:${role.name}:${prompt.value}');
    return switch (refineEmptySlotHandler) {
      final handler? => handler(outfitId, role, prompt),
      null => Future.value(testAlternatives(6, prefix: 'refined')),
    };
  }

  @override
  Future<Outfit> swap(String outfitId, String itemId, String productId) {
    calls.add('swap:$outfitId:$itemId:$productId');
    return switch (swapHandler) {
      final handler? => handler(outfitId, itemId, productId),
      null => Future.value(testOutfit('$outfitId-swapped')),
    };
  }

  @override
  Future<Outfit> remove(String outfitId, String itemId) {
    calls.add('remove:$outfitId:$itemId');
    return switch (removeHandler) {
      final handler? => handler(outfitId, itemId),
      null => Future.value(testOutfit('$outfitId-removed')),
    };
  }

  @override
  Future<Outfit> add(String outfitId, GarmentRole role, String productId) {
    calls.add('add:$outfitId:${role.name}:$productId');
    return switch (addHandler) {
      final handler? => handler(outfitId, role, productId),
      null => Future.value(testOutfit('$outfitId-added')),
    };
  }

  @override
  Future<ProductDetail> getProduct(String productId) {
    calls.add('getProduct:$productId');
    return switch (productHandler) {
      final handler? => handler(productId),
      null => Future.value(testProductDetail(productId)),
    };
  }
}
