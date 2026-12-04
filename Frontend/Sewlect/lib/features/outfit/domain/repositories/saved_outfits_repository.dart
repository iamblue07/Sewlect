import 'package:sewlect/features/outfit/domain/models/outfit_list_page.dart';

abstract interface class SavedOutfitsRepository {
  Future<OutfitListPage> saved({required int pageIndex, required int size});

  Future<OutfitListPage> liked({required int pageIndex, required int size});
}
