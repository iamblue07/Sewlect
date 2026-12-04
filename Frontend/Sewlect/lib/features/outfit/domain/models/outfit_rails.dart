import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';

part 'outfit_rails.freezed.dart';

@freezed
abstract class OutfitRails with _$OutfitRails {
  const factory({required String outfitId, required List<Rail> rails}) =
      _OutfitRails;
}
