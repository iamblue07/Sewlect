import 'package:flutter/widgets.dart';

/// The tag a piece's photo flies under from the feed card to the overview.
///
/// Both ends build it from the same ids, so the card and the overview agree.
Object outfitPhotoHeroTag({required String outfitId, required String itemId}) =>
    ('outfit-photo', outfitId, itemId);

/// Wraps a piece's photo so it flies from the feed card into the overview.
class OutfitPhotoHero extends StatelessWidget {
  const new({
    required this.outfitId,
    required this.itemId,
    required this.child,
    super.key,
  });

  final String outfitId;
  final String itemId;
  final Widget child;

  @override
  Widget build(BuildContext context) => Hero(
    tag: outfitPhotoHeroTag(outfitId: outfitId, itemId: itemId),
    child: child,
  );
}
