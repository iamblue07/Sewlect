import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/admin/domain/models/admin_job.dart';

part 'admin_job_page.freezed.dart';

@freezed
abstract class AdminJobPage with _$AdminJobPage {
  const factory({
    required List<AdminJob> items,
    required int page,
    required int totalPages,
    required int totalElements,
  }) = _AdminJobPage;

  const new _();

  bool get hasMore => page + 1 < totalPages;
}
