import 'package:sewlect/features/feed/domain/models/feed_search_result.dart';

abstract interface class FeedSearchRepository {
  Future<FeedSearchResult> search(
    String prompt, {
    required bool forSomeoneElse,
  });
}
