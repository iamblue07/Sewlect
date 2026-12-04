import 'package:sewlect/features/social/domain/models/engagement.dart';

abstract interface class InteractionRepository {
  Future<Engagement> setLiked(String outfitId, {required bool liked});

  Future<Engagement> setSaved(String outfitId, {required bool saved});
}
