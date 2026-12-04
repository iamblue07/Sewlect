import 'package:sewlect/features/social/social.dart';

final class FakeInteractionRepository implements InteractionRepository {
  Future<Engagement> Function(String outfitId, {required bool liked})?
  likeHandler;
  Future<Engagement> Function(String outfitId, {required bool saved})?
  saveHandler;
  final List<(String, String, bool)> calls = [];

  @override
  Future<Engagement> setLiked(String outfitId, {required bool liked}) {
    calls.add((outfitId, 'like', liked));
    return switch (likeHandler) {
      final handler? => handler(outfitId, liked: liked),
      null => Future.value(
        Engagement(
          likeCount: liked ? 13 : 12,
          likedByViewer: liked,
          savedByViewer: false,
        ),
      ),
    };
  }

  @override
  Future<Engagement> setSaved(String outfitId, {required bool saved}) {
    calls.add((outfitId, 'save', saved));
    return switch (saveHandler) {
      final handler? => handler(outfitId, saved: saved),
      null => Future.value(
        Engagement(likeCount: 12, likedByViewer: false, savedByViewer: saved),
      ),
    };
  }
}
