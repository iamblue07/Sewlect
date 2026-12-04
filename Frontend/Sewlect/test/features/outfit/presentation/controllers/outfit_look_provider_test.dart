import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/outfit_look_provider.dart';
import 'package:sewlect/features/outfit/presentation/state/look_pieces.dart';
import 'package:sewlect/features/outfit/presentation/state/outfit_look.dart';

import '../../../../helpers/fake_outfit_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  late FakeOutfitRepository repository;
  late ProviderContainer container;
  late Map<String, Completer<ProductDetail>> answers;

  final outfit = testOutfit('o1');
  final key = LookPieces.of(outfit);

  setUp(() {
    answers = {for (final id in key.productIds) id: Completer()};
    repository = FakeOutfitRepository()
      ..productHandler = (id) =>
          answers[id]?.future ?? Future.value(testProductDetail(id));
    container = ProviderContainer.test(
      overrides: [outfitRepositoryProvider.overrideWithValue(repository)],
    )..listen(outfitLookProvider(key), (_, _) {});
  });

  OutfitLook look() => container.read(outfitLookProvider(key));

  Future<void> answer(int index) async {
    final id = key.productIds[index];
    answers[id]!.complete(testProductDetail(id));
    await container.pump();
  }

  test('goes from loading to partial to complete', () async {
    expect(look().loading, isTrue);
    expect(look().summary.isEmpty, isTrue);

    await answer(0);
    expect(look().pieces[key.productIds[0]], isA<PieceFactsLoaded>());
    expect(look().loading, isTrue);
    expect(look().summary.fabrics, ['Cotton']);

    await answer(1);
    await answer(2);
    expect(look().loading, isFalse);
  });

  test('one failing product leaves the others', () async {
    answers[key.productIds[0]]!.completeError(const AppFailure.network());
    await answer(1);
    await answer(2);

    expect(look().pieces[key.productIds[0]], isA<PieceFactsFailed>());
    expect(look().failed, isFalse);
    expect(look().summary.fabrics, ['Cotton']);
  });

  test('a like does not refetch and an edit does', () async {
    final liked = outfit.copyWith(
      engagement: outfit.engagement.copyWith(likedByViewer: true),
    );

    container.read(outfitLookProvider(LookPieces.of(liked)));
    expect(repository.calls, hasLength(3));

    container.listen(
      outfitLookProvider(LookPieces.of(testOutfit('o2'))),
      (_, _) {},
    );
    await container.pump();
    expect(repository.calls, hasLength(6));
  });
}
