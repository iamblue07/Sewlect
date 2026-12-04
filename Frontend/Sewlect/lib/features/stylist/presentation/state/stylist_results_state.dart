import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/feed/feed.dart';

part 'stylist_results_state.freezed.dart';

@freezed
abstract class StylistResultsState with _$StylistResultsState {
  const factory({
    required List<FeedEntry> entries,
    String? title,
    @Default(false) bool forSomeoneElse,
  }) = _StylistResultsState;
}
