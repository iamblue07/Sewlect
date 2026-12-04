import 'package:sewlect/features/outfit/outfit.dart';

import 'outfit_fixtures.dart';

typedef ListHandler = Future<OutfitListPage> Function(int pageIndex, int size);

final class FakeSavedOutfitsRepository implements SavedOutfitsRepository {
  new({this.savedHandler, this.likedHandler});

  factory listing({
    List<Outfit> saved = const [],
    List<Outfit> liked = const [],
  }) => FakeSavedOutfitsRepository(
    savedHandler: (index, size) async => pageOf(saved, index, size),
    likedHandler: (index, size) async => pageOf(liked, index, size),
  );

  ListHandler? savedHandler;
  ListHandler? likedHandler;
  final List<String> calls = [];

  static OutfitListPage pageOf(List<Outfit> all, int index, int size) =>
      OutfitListPage(
        outfits: all.skip(index * size).take(size).toList(),
        pageIndex: index,
        totalCount: all.length,
        hasMore: (index + 1) * size < all.length,
      );

  @override
  Future<OutfitListPage> saved({required int pageIndex, required int size}) {
    calls.add('saved:$pageIndex:$size');
    return savedHandler?.call(pageIndex, size) ??
        Future.value(pageOf(const [], pageIndex, size));
  }

  @override
  Future<OutfitListPage> liked({required int pageIndex, required int size}) {
    calls.add('liked:$pageIndex:$size');
    return likedHandler?.call(pageIndex, size) ??
        Future.value(pageOf(const [], pageIndex, size));
  }
}

List<Outfit> savedOutfits(int count, {bool saved = true, bool liked = false}) =>
    [
      for (var index = 0; index < count; index++)
        testOutfit(
          's$index',
          engagement: testEngagement.copyWith(
            savedByViewer: saved,
            likedByViewer: liked,
          ),
        ),
    ];
