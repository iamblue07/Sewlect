import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/catalog_audit.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';
import 'package:sewlect/features/admin/presentation/widgets/attribute_row.dart';
import 'package:sewlect/features/admin/presentation/widgets/audit_card.dart';
import 'package:sewlect/features/admin/presentation/widgets/score_gauge.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late List<String> events;

  setUp(() => events = []);

  Future<void> pumpCard(
    WidgetTester tester,
    CatalogAudit audit, {
    AuditDraft draft = const AuditDraft(),
    bool acting = false,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 1250) * goldenPixelRatio
      ..devicePixelRatio = goldenPixelRatio;
    addTearDown(tester.view.reset);
    final container = await testContainer();
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: AuditCard(
              audit: audit,
              draft: draft,
              acting: acting,
              onToggle: (a) => events.add('toggle:${a.name}'),
              onPick: (a, value) => events.add('pick:${a.name}:$value'),
              onClear: (a) => events.add('clear:${a.name}'),
              onChange: (a) => events.add('edit:${a.name}'),
              onApply: () => events.add('apply'),
              onRetire: () => events.add('retire'),
              onDismiss: () => events.add('dismiss'),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
  }

  final review =
      testAudit(
        id: 'audit-2',
        verdict: AuditVerdict.review,
        name: 'Mystery bundle',
        suggestions: const [],
      ).copyWith(
        scores: const {AuditCheck.singleItem: 0.9, AuditCheck.name: 0.2},
        thresholds: const {AuditCheck.name: 0.5},
      );

  final retire =
      testAudit(
        id: 'audit-3',
        verdict: AuditVerdict.retire,
        name: 'Gift box',
        suggestions: const [],
      ).copyWith(
        scores: const {AuditCheck.singleItem: 0.1},
        thresholds: const {AuditCheck.singleItem: 0.5},
      );

  /// A review card whose colour is low: the judge keeps "Blue".
  final keptColour =
      testAudit(
        id: 'audit-4',
        verdict: AuditVerdict.review,
        suggestions: const [
          AuditSuggestion(
            attribute: AuditAttribute.baseColour,
            current: 'Blue',
            suggested: 'Blue',
            confidence: 0.4,
            differsFromCurrent: false,
            top: [
              RankedOption(value: 'Blue', probability: 0.4),
              RankedOption(value: 'Navy Blue', probability: 0.3),
              RankedOption(value: 'Black', probability: 0.12),
              RankedOption(value: 'Teal', probability: 0.08),
              RankedOption(value: 'Grey', probability: 0.05),
            ],
          ),
        ],
      ).copyWith(
        scores: const {AuditCheck.singleItem: 0.9, AuditCheck.baseColour: 0.4},
      );

  group('a flagged value', () {
    testWidgets('shows the current value and that the judge keeps it', (
      tester,
    ) async {
      await pumpCard(tester, keptColour);

      expect(find.text('Blue'), findsOne);
      expect(find.text(testL10n.adminAuditKeeps(40)), findsOne);
      expect(find.text(testL10n.adminAuditUsingChange), findsNothing);
      expect(find.textContaining('Apply'), findsNothing);
    });

    testWidgets('offers the next three values as quick picks', (tester) async {
      await pumpCard(tester, keptColour);

      expect(
        [
          for (final chip in tester.widgetList<SewlectChip>(
            find.descendant(
              of: find.byType(AttributeRow),
              matching: find.byType(SewlectChip),
            ),
          ))
            chip.label,
        ],
        [
          testL10n.adminAuditQuickPick('Navy Blue', 30),
          testL10n.adminAuditQuickPick('Black', 12),
          testL10n.adminAuditQuickPick('Teal', 8),
        ],
      );

      await tester.tap(
        find.text(testL10n.adminAuditQuickPick('Navy Blue', 30)),
      );

      expect(events, ['pick:baseColour:Navy Blue']);
    });

    testWidgets('a picked value is pending, and tapping it again clears it', (
      tester,
    ) async {
      await pumpCard(
        tester,
        keptColour,
        draft: const AuditDraft(
          edits: {AuditAttribute.baseColour: 'Navy Blue'},
        ),
      );

      expect(
        find.text(testL10n.adminAuditChange('Blue', 'Navy Blue')),
        findsOne,
      );
      expect(find.text(testL10n.adminAuditEdited), findsOne);
      expect(find.text(testL10n.adminAuditApply(1)), findsOne);

      await tester.tap(
        find.text(testL10n.adminAuditQuickPick('Navy Blue', 30)),
      );

      expect(events, ['clear:baseColour']);
    });

    testWidgets('a low value with no second look says so', (tester) async {
      await pumpCard(tester, testAudit(suggestions: const []));

      expect(find.text(testL10n.adminAuditNoSuggestion), findsNWidgets(2));
    });

    testWidgets('golden: kept colour', tags: goldenTag, (tester) async {
      await pumpCard(tester, keptColour);

      await expectScreenGolden('admin_audit_card_review_colour');
    });

    testWidgets('golden: changed by hand', tags: goldenTag, (tester) async {
      await pumpCard(
        tester,
        keptColour,
        draft: const AuditDraft(
          edits: {AuditAttribute.baseColour: 'Navy Blue'},
        ),
      );

      await expectScreenGolden('admin_audit_card_review_manual');
    });
  });

  group('a fix card', () {
    testWidgets('shows each change as before and after', (tester) async {
      await pumpCard(tester, testAudit());

      expect(find.text(testL10n.adminAuditChange('Men', 'Women')), findsOne);
      expect(
        find.text(testL10n.adminAuditChange('Blue', 'Navy Blue')),
        findsOne,
      );
      expect(find.text(testL10n.adminAuditApply(2)), findsOne);
      expect(find.text(testL10n.adminAuditConfidence(90)), findsOne);
    });

    testWidgets('shows failing checks, and the fine ones on request', (
      tester,
    ) async {
      await pumpCard(tester, testAudit());
      List<String> gauges() => [
        for (final gauge in tester.widgetList<ScoreGauge>(
          find.byType(ScoreGauge),
        ))
          gauge.label,
      ];
      final failing = [
        testL10n.checkLabel(AuditCheck.gender),
        testL10n.checkLabel(AuditCheck.baseColour),
      ];
      expect(gauges(), unorderedEquals(failing));

      await tester.tap(find.text(testL10n.adminAuditFineChecks(1)));
      await settleAssets(tester);

      expect(gauges(), [
        ...gauges().take(2),
        testL10n.checkLabel(AuditCheck.singleItem),
      ]);
    });

    testWidgets('a switched off change leaves the count and the tick', (
      tester,
    ) async {
      await pumpCard(
        tester,
        testAudit(),
        draft: const AuditDraft(off: {AuditAttribute.gender}),
      );

      expect(find.text(testL10n.adminAuditApply(1)), findsOne);
      // Each toggle says which state it is in.
      final toggles = tester.widgetList<SewlectChip>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SewlectChip &&
              (widget.label == testL10n.adminAuditUseChange ||
                  widget.label == testL10n.adminAuditUsingChange),
        ),
      );
      expect(
        [for (final chip in toggles) (chip.label, chip.selected)],
        [
          (testL10n.adminAuditUseChange, false),
          (testL10n.adminAuditUsingChange, true),
        ],
      );
    });

    testWidgets('the buttons call back', (tester) async {
      await pumpCard(tester, testAudit());

      await tester.tap(find.text(testL10n.adminAuditApply(2)));
      await tester.tap(find.text(testL10n.adminAuditRetire));
      await tester.tap(find.text(testL10n.adminAuditLooksFine));
      await tester.tap(find.text(testL10n.adminAuditEdit).first);
      await tester.tap(find.text(testL10n.adminAuditUsingChange).last);

      expect(events, [
        'apply',
        'retire',
        'dismiss',
        'edit:gender',
        'toggle:baseColour',
      ]);
    });

    testWidgets('nothing can be pressed while it is being decided', (
      tester,
    ) async {
      await pumpCard(tester, testAudit(), acting: true);

      await tester.tap(find.text(testL10n.adminAuditRetire));
      await tester.tap(find.text(testL10n.adminAuditLooksFine));

      expect(events, isEmpty);
    });

    testWidgets('golden: fix', tags: goldenTag, (tester) async {
      await pumpCard(tester, testAudit());

      await expectScreenGolden('admin_audit_card_fix');
    });

    testWidgets('golden: fix with an edit and a change off', tags: goldenTag, (
      tester,
    ) async {
      await pumpCard(
        tester,
        testAudit(),
        draft: const AuditDraft(
          off: {AuditAttribute.gender},
          edits: {AuditAttribute.baseColour: 'Black'},
        ),
      );

      await expectScreenGolden('admin_audit_card_fix_edited');
    });
  });

  group('a review card', () {
    testWidgets('has no apply button and says why', (tester) async {
      await pumpCard(tester, review);

      expect(find.text(testL10n.adminAuditReviewName), findsOne);
      expect(find.textContaining('Apply'), findsNothing);
    });

    testWidgets('golden: review', tags: goldenTag, (tester) async {
      await pumpCard(tester, review);

      await expectScreenGolden('admin_audit_card_review');
    });
  });

  group('a retire card', () {
    testWidgets('puts Retire first and says why', (tester) async {
      await pumpCard(tester, retire);

      expect(find.text(testL10n.adminAuditRetireWhy), findsOne);
      expect(find.text(testL10n.adminAuditApply(0)), findsNothing);
    });

    testWidgets('golden: retire', tags: goldenTag, (tester) async {
      await pumpCard(tester, retire);

      await expectScreenGolden('admin_audit_card_retire');
    });
  });
}
