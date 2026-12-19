import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/feed/domain/enums/relaxed_rule.dart';
import 'package:sewlect/features/feed/domain/models/feed_search_result.dart';
import 'package:sewlect/features/feed/domain/repositories/feed_search_repository.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiFeedSearchRepository implements FeedSearchRepository {
  new({required this._client});

  final AiPromptClient _client;

  @override
  Future<FeedSearchResult> search(
    String prompt, {
    required bool forSomeoneElse,
  }) async {
    final response = await guardApiCall(
      () => _client.generate(
        body: PromptGenerationRequest(
          prompt: prompt,
          matchProfile: !forSomeoneElse,
        ),
      ),
    );
    return FeedSearchResult(
      outfits: [for (final outfit in response.outfits) outfit.toDomain()],
      fallback: response.fallback,
      relaxedRules: {
        for (final rule in response.relaxedRules)
          ?switch (rule) {
            PromptSearchResponseRelaxedRulesItemKnown(:final value) =>
              switch (value) {
                PromptSearchResponseRelaxedRulesItemValue.warmth =>
                  RelaxedRule.warmth,
                PromptSearchResponseRelaxedRulesItemValue.formality =>
                  RelaxedRule.formality,
              },
            PromptSearchResponseRelaxedRulesItemUnknown() => null,
          },
      },
    );
  }
}
