import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/feed/feed.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_handoff_provider.dart';
import 'package:sewlect/features/stylist/presentation/controllers/stylist_results_controller.dart';
import 'package:sewlect/features/stylist/presentation/state/stylist_results_state.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/fake_stylist_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';
import '../../../../helpers/stylist_fixtures.dart';

void main() {
  late FakeStylistRepository repository;
  late FakeInteractionRepository interactions;
  late ProviderContainer container;

  final provider = stylistResultsControllerProvider('c1');

  StylistResultsController controller() => container.read(provider.notifier);

  StylistResultsState state() => container.read(provider).requireValue;

  List<String> ids() => [
    for (final entry in state().entries) entry.outfit.outfitId,
  ];

  final outfits = [
    for (var index = 0; index < 7; index++) testOutfit('o$index'),
  ];

  setUp(() {
    repository = FakeStylistRepository()
      ..resultsHandler = (_) async => testResults(outfits: outfits);
    interactions = FakeInteractionRepository();
  });

  Future<void> start() async {
    container =
        await testContainer(stylist: repository, interactions: interactions)
          ..listen(provider, (_, _) {});
    await container.read(provider.future);
  }

  test('lays the outfits out as the feed does', () async {
    await start();

    expect(
      [for (final entry in state().entries) entry.layout],
      [for (final entry in FeedEntries.append(const [], outfits)) entry.layout],
    );
    expect(state().title, 'Garden wedding in June');
    expect(state().forSomeoneElse, isFalse);
  });

  test('uses results handed over by the chat', () async {
    container = await testContainer(stylist: repository);
    container
        .read(stylistHandoffProvider)
        .offerResults('c1', testResults(outfits: [testOutfit('handed')]));
    container.listen(provider, (_, _) {});
    await container.read(provider.future);

    expect(ids(), ['handed']);
    expect(repository.calls, isEmpty);
  });

  test('liking updates the card and publishes the change', () async {
    await start();

    await controller().toggleLike('o1');

    expect(state().entries[1].outfit.engagement.likedByViewer, isTrue);
  });

  test('saving updates the card', () async {
    await start();

    await controller().toggleSave('o2');

    expect(state().entries[2].outfit.engagement.savedByViewer, isTrue);
  });

  test('an edit made elsewhere replaces the card and its swing mark', () async {
    await start();
    controller().markSwung('o0');

    container
        .read(outfitReplacementsProvider.notifier)
        .replace('o0', testOutfit('edited'));
    await Future<void>.delayed(Duration.zero);

    expect(ids().first, 'edited');
    expect(controller().hasSwung('edited'), isTrue);
    expect(controller().hasSwung('o0'), isFalse);
  });
}
