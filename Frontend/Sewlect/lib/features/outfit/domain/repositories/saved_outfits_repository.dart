import 'package:sewlect/core/paging/paged.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

abstract interface class SavedOutfitsRepository {
  Future<Paged<Outfit>> saved({required int pageIndex, required int size});

  Future<Paged<Outfit>> liked({required int pageIndex, required int size});
}
