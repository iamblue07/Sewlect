import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/feed/data/repositories/api_feed_search_repository.dart';
import 'package:sewlect/features/feed/domain/repositories/feed_search_repository.dart';

part 'feed_search_repository_provider.g.dart';

@Riverpod(keepAlive: true)
FeedSearchRepository feedSearchRepository(Ref ref) =>
    ApiFeedSearchRepository(client: ref.watch(sewlectApiProvider).aiPrompt);
