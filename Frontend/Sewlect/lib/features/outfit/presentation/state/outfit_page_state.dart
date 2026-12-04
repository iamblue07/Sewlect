import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';
import 'package:sewlect/features/outfit/presentation/state/rail_refinement.dart';

part 'outfit_page_state.freezed.dart';

@freezed
abstract class OutfitPageState with _$OutfitPageState {
  const factory({
    required Outfit outfit,
    List<Rail>? rails,
    AppFailure? railsFailure,
    @Default(<GarmentRole>{}) Set<GarmentRole> loadingMore,
    @Default(<GarmentRole>{}) Set<GarmentRole> expanded,
    @Default(false) bool editing,
    GarmentRole? menuRole,
    @Default(<GarmentRole, RailRefinement>{})
    Map<GarmentRole, RailRefinement> refinements,
  }) = _OutfitPageState;

  const new _();

  bool get railsLoaded => rails != null;

  List<Rail> get displayRails =>
      rails ??
      [
        for (final item in outfit.itemsHeadToToe)
          Rail(
            role: item.role,
            itemId: item.itemId,
            current: item,
            removable: item.removable,
            alternatives: const [],
          ),
      ];
}
