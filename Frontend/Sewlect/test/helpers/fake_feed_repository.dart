import 'package:sewlect/features/feed/domain/models/feed_batch.dart';
import 'package:sewlect/features/feed/domain/models/feed_item.dart';
import 'package:sewlect/features/feed/domain/repositories/feed_repository.dart';

typedef FeedHandler = Future<FeedBatch> Function(String? cursor);

final class FakeFeedRepository implements FeedRepository {
  new(this.handler) : _servesUnseenOnly = false;

  /// Pages that are served once, like the server's queue: asking from the front
  /// again, after the first page went out, finds nothing new until the feed is
  /// reset.
  new paged(List<List<FeedItem>> pages)
    : handler = ((cursor) async {
        final index = cursor == null ? 0 : int.parse(cursor.split('-').last);
        return FeedBatch(
          items: pages[index],
          nextCursor: index + 1 < pages.length ? 'page-${index + 1}' : null,
        );
      }),
      _servesUnseenOnly = true;

  FeedHandler handler;
  final bool _servesUnseenOnly;
  bool _frontServed = false;
  final List<String?> cursors = [];

  /// How many times the feed was reset, and what resetting does.
  int resets = 0;
  Future<void> Function() onReset = () async {};

  @override
  Future<FeedBatch> page({String? cursor}) async {
    cursors.add(cursor);
    final fromFront = _servesUnseenOnly && cursor == null;
    if (fromFront && _frontServed) {
      return const FeedBatch(items: []);
    }
    final batch = await handler(cursor);
    if (fromFront) {
      _frontServed = true;
    }
    return batch;
  }

  @override
  Future<void> reset() {
    resets++;
    _frontServed = false;
    return onReset();
  }
}
