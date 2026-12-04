import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/outfit.dart';

import '../../../../helpers/outfit_fixtures.dart';

void main() {
  late ProviderContainer container;
  late List<OutfitReplacement> published;

  OutfitReplacements replacements() =>
      container.read(outfitReplacementsProvider.notifier);

  setUp(() {
    container = ProviderContainer.test();
    published = [];
    container.listen(outfitReplacementsProvider, (_, next) {
      if (next != null) {
        published.add(next);
      }
    });
  });

  test('nothing is published at first', () {
    expect(container.read(outfitReplacementsProvider), isNull);
  });

  test('a replacement names the outfit it replaces', () {
    final next = testOutfit('o2');

    replacements().replace('o1', next);

    expect(published.single, OutfitReplacement(previousId: 'o1', next: next));
  });

  test('undo publishes the reverse replacement', () {
    final previous = testOutfit('o1');
    final next = testOutfit('o2');

    replacements().undo(next: next, previous: previous);

    expect(published.single.previousId, 'o2');
    expect(published.single.next, previous);
  });

  test('the same replacement twice in a row is published twice', () {
    final next = testOutfit('o2');

    replacements()
      ..replace('o1', next)
      ..replace('o1', next);

    expect(published, hasLength(2));
  });

  test('undo still works after the page that offered it is gone', () {
    final previous = testOutfit('o1');
    final next = testOutfit('o2');

    replacements()
      ..replace('o1', next)
      ..undo(next: next, previous: previous);

    expect(published.map((event) => event.previousId), ['o1', 'o2']);
    expect(published.last.next, previous);
  });
}
