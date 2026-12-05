import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';

part 'tryon_list_page.freezed.dart';

@freezed
abstract class TryonListPage with _$TryonListPage {
  const factory({
    required List<TryonSummary> items,
    required int totalCount,
    required int pageIndex,
    required bool hasMore,
  }) = _TryonListPage;
}
