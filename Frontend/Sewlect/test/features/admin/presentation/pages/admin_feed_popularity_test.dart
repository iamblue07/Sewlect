import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/models/admin_overview.dart';
import 'package:sewlect/features/admin/presentation/pages/admin_console_page.dart';
import 'package:sewlect/features/admin/presentation/widgets/console_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminOverviewRepository overview;

  final refreshed = DateTime.utc(2026, 12, 19, 14, 5);
  final refreshedText = DateFormat.MMMd().add_Hm().format(refreshed.toLocal());

  setUp(() => overview = FakeAdminOverviewRepository());

  Future<void> pumpConsole(WidgetTester tester, FeedOverview feed) async {
    overview.current = testOverview(feed: feed);
    tester.view
      ..physicalSize = const Size(390, 3000) * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer(
      adminOverview: overview,
      adminJobs: FakeAdminJobsRepository(),
      adminModels: FakeAdminModelsRepository(),
    );
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: AdminConsolePage(
            onBack: () {},
            onOpenJob: (_) {},
            onOpenHistory: (_) {},
            onOpenAudit: () {},
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  Finder inFeed(Finder finder) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is ConsoleSection && widget.section == AdminSection.feed,
    ),
    matching: finder,
  );

  group('the popularity line in the feed section', () {
    testWidgets('gives the count and when it was counted', (tester) async {
      await pumpConsole(
        tester,
        FeedOverview(popularOutfits: 12400, popularityRefreshedAt: refreshed),
      );

      final count = testL10n.adminPopularOutfits(12400, '12,400');
      expect(
        inFeed(
          find.text(
            '$count ${testL10n.adminPopularityRefreshed(refreshedText)}',
          ),
        ),
        findsOneWidget,
      );
      expect(count, contains('12,400'));
      expect(inFeed(find.text(testL10n.adminPopularityPending)), findsNothing);
    });

    testWidgets('says zero outright, with the time it was counted', (
      tester,
    ) async {
      await pumpConsole(
        tester,
        FeedOverview(popularOutfits: 0, popularityRefreshedAt: refreshed),
      );

      final count = testL10n.adminPopularOutfits(0, '0');
      expect(
        inFeed(
          find.text(
            '$count ${testL10n.adminPopularityRefreshed(refreshedText)}',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('says it was not counted yet when there is no time', (
      tester,
    ) async {
      await pumpConsole(tester, const FeedOverview(popularOutfits: 0));

      expect(
        inFeed(find.text(testL10n.adminPopularityPending)),
        findsOneWidget,
      );
      expect(inFeed(find.textContaining('refreshed')), findsNothing);
    });

    testWidgets('is read only: no button comes with it', (tester) async {
      await pumpConsole(
        tester,
        FeedOverview(popularOutfits: 5, popularityRefreshedAt: refreshed),
      );

      final line = inFeed(
        find.textContaining(testL10n.adminPopularityRefreshed(refreshedText)),
      );
      expect(
        find.ancestor(of: line, matching: find.byType(SewlectButton)),
        findsNothing,
      );
    });
  });

  group('goldens', () {
    testWidgets('counted', tags: goldenTag, (tester) async {
      await pumpConsole(
        tester,
        FeedOverview(popularOutfits: 12400, popularityRefreshedAt: refreshed),
      );

      await expectScreenGolden('admin_feed_popularity');
    });

    testWidgets('not counted yet', tags: goldenTag, (tester) async {
      await pumpConsole(tester, const FeedOverview(popularOutfits: 0));

      await expectScreenGolden('admin_feed_popularity_pending');
    });
  });
}
