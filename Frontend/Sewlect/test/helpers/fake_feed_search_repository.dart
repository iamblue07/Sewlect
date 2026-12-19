import 'dart:async';

import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';

typedef FeedSearchHandler = Future<FeedSearchResult> Function(
  String prompt, {
  required bool forSomeoneElse,
});

final class FakeFeedSearchRepository implements FeedSearchRepository {
  new([FeedSearchHandler? handler])
    : handler =
          handler ??
          ((_, {required forSomeoneElse}) async =>
              const FeedSearchResult(outfits: [], fallback: false));

  new found(
    List<Outfit> outfits, {
    bool fallback = false,
    Set<RelaxedRule> relaxedRules = const {},
  }) : handler = ((_, {required forSomeoneElse}) async => FeedSearchResult(
         outfits: outfits,
         fallback: fallback,
         relaxedRules: relaxedRules,
       ));

  new pending()
    : handler = ((_, {required forSomeoneElse}) =>
          Completer<FeedSearchResult>().future);

  FeedSearchHandler handler;
  final List<(String, bool)> calls = [];

  @override
  Future<FeedSearchResult> search(
    String prompt, {
    required bool forSomeoneElse,
  }) {
    calls.add((prompt, forSomeoneElse));
    return handler(prompt, forSomeoneElse: forSomeoneElse);
  }
}
