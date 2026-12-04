import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';

part 'rail.freezed.dart';

@freezed
abstract class Rail with _$Rail {
  const factory({
    required GarmentRole role,
    required bool removable,
    required List<Alternative> alternatives,
    String? itemId,
    OutfitItem? current,
  }) = _Rail;

  const new _();

  bool get isEmpty => current == null;
}
