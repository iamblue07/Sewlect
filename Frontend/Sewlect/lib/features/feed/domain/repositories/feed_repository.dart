import 'package:sewlect/features/feed/domain/models/feed_batch.dart';

abstract interface class FeedRepository {
  Future<FeedBatch> page({String? cursor});

  /// Throws the feed away so the next page is built fresh. Rate limited, so it
  /// can fail with a rate-limited failure.
  Future<void> reset();
}
