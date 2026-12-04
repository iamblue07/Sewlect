import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/feed/data/repositories/api_feed_repository.dart';
import 'package:sewlect/features/feed/domain/repositories/feed_repository.dart';

part 'feed_repository_provider.g.dart';

@Riverpod(keepAlive: true)
FeedRepository feedRepository(Ref ref) =>
    ApiFeedRepository(feed: ref.watch(sewlectApiProvider).feed);
