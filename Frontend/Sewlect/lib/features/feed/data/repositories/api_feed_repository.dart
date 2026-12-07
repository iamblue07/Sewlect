import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/feed/data/mappers/feed_mapper.dart';
import 'package:sewlect/features/feed/domain/models/feed_batch.dart';
import 'package:sewlect/features/feed/domain/repositories/feed_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiFeedRepository implements FeedRepository {
  new({required this._feed});

  final FeedClient _feed;

  @override
  Future<FeedBatch> page({String? cursor}) async =>
      (await guardApiCall(() => _feed.getFeed(cursor: cursor))).toDomain();

  @override
  Future<void> reset() => guardApiCall(_feed.reset);
}
