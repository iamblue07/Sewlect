import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/wear_fact.dart';

part 'wear_profile.freezed.dart';

/// A piece and the wear facts the outfit engine knows about it.
@freezed
abstract class WearProfile with _$WearProfile {
  const factory({
    required String productId,
    required List<WearFact> facts,
    String? name,
    String? articleType,

    /// The piece's garment role as the server names it, such as `TOP`.
    String? garmentRole,

    /// When the piece was profiled. Null while it isn't.
    DateTime? profiledAt,
  }) = _WearProfile;
}
