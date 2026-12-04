import 'package:sewlect/features/feed/domain/models/feed_batch.dart';

abstract interface class FeedRepository {
  Future<FeedBatch> page({String? cursor});
}
