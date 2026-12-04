import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_replacement.dart';

part 'outfit_replacements.g.dart';

void listenToOutfitReplacements(
  Ref ref,
  void Function(OutfitReplacement replacement) onReplacement,
) {
  final subscription = ref.container.listen(outfitReplacementsProvider, (
    _,
    replacement,
  ) {
    if (replacement != null) {
      onReplacement(replacement);
    }
  });
  ref.onDispose(subscription.close);
}

@Riverpod(keepAlive: true)
class OutfitReplacements extends _$OutfitReplacements {
  @override
  OutfitReplacement? build() => null;

  @override
  bool updateShouldNotify(
    OutfitReplacement? previous,
    OutfitReplacement? next,
  ) => true;

  void replace(String previousId, Outfit next) {
    state = OutfitReplacement(previousId: previousId, next: next);
  }

  void undo({required Outfit next, required Outfit previous}) {
    replace(next.outfitId, previous);
  }
}
