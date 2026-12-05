import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/tryon/data/repositories/tryon_repository_provider.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_summary.dart';
import 'package:sewlect/features/tryon/presentation/state/tryon_tuning.dart';

part 'tryon_lookup.g.dart';

@Riverpod(retry: noAutomaticRetry)
Future<TryonSummary?> tryonLookup(Ref ref, String id) async {
  final repository = ref.watch(tryonRepositoryProvider);
  for (var page = 0; page < TryonTuning.historyLookupPages; page++) {
    final result = await repository.history(page: page);
    final found = result.items.where((item) => item.id == id).firstOrNull;
    if (found != null || !result.hasMore) {
      return found;
    }
  }
  return null;
}
