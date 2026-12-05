import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_list_page.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';

part 'tryon_history_state.freezed.dart';

@freezed
abstract class TryonHistoryState with _$TryonHistoryState {
  const factory({
    @Default(<TryonListPage>[]) List<TryonListPage> pages,
    @Default(false) bool loadingMore,
    AppFailure? loadMoreFailure,
  }) = _TryonHistoryState;

  const new _();

  List<TryonSummary> get items {
    final ids = <String>{};
    return [
      for (final page in pages)
        for (final item in page.items)
          if (ids.add(item.id)) item,
    ];
  }

  int get totalCount => pages.lastOrNull?.totalCount ?? 0;

  int? get nextPage {
    final last = pages.lastOrNull;
    return last != null && last.hasMore ? last.pageIndex + 1 : null;
  }
}
