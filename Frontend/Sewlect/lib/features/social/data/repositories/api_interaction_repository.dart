import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/features/social/data/mappers/engagement_mapper.dart';
import 'package:sewlect/features/social/domain/models/engagement.dart';
import 'package:sewlect/features/social/domain/repositories/interaction_repository.dart';
import 'package:sewlect_api/sewlect_api.dart';

final class ApiInteractionRepository implements InteractionRepository {
  new({required this._interactions});

  final SocialInteractionsClient _interactions;

  @override
  Future<Engagement> setLiked(String outfitId, {required bool liked}) async {
    final state = await guardApiCall(
      () => liked
          ? _interactions.like(outfitId: outfitId)
          : _interactions.unlike(outfitId: outfitId),
    );
    return state.toEngagement();
  }

  @override
  Future<Engagement> setSaved(String outfitId, {required bool saved}) async {
    final state = await guardApiCall(
      () => saved
          ? _interactions.save(outfitId: outfitId)
          : _interactions.unsave(outfitId: outfitId),
    );
    return state.toEngagement();
  }
}
