import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/paging/paging_tuning.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/stylist/data/repositories/stylist_repository_provider.dart';
import 'package:sewlect/features/stylist/domain/models/landing_choice.dart';

part 'stylist_landing_provider.g.dart';

@Riverpod(retry: noAutomaticRetry)
Future<String?> stylistLanding(Ref ref) async {
  try {
    final page = await ref
        .watch(stylistRepositoryProvider)
        .history(pageIndex: 0, size: PagingTuning.pageSize);
    return LandingChoice.resumeId(page.items);
  } on AppFailure {
    return null;
  }
}
