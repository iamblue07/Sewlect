import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';

part 'outfit_replacement.freezed.dart';

@freezed
abstract class OutfitReplacement with _$OutfitReplacement {
  const factory({required String previousId, required Outfit next}) =
      _OutfitReplacement;
}
