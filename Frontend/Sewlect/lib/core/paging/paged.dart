import 'package:freezed_annotation/freezed_annotation.dart';

part 'paged.freezed.dart';

/// One page of a numbered list, the first being 0.
@freezed
abstract class Paged<T> with _$Paged<T> {
  const factory({
    required List<T> items,
    required int pageIndex,
    required int totalCount,
    required bool hasMore,
  }) = _Paged<T>;

  /// From the page fields the server sends with every numbered list.
  factory of({
    required List<T> items,
    required int page,
    required int totalPages,
    required int totalElements,
  }) => Paged(
    items: items,
    pageIndex: page,
    totalCount: totalElements,
    hasMore: page + 1 < totalPages,
  );
}
