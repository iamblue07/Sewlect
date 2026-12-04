import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/models/stylist_search.dart';

part 'stylist_results.freezed.dart';

@freezed
abstract class StylistResults with _$StylistResults {
  const factory({
    required ConversationStatus status,
    required List<StylistSearch> searches,
  }) = _StylistResults;

  const new _();

  List<Outfit> get outfits => [
    for (final search in searches) ...search.outfits,
  ];
}
