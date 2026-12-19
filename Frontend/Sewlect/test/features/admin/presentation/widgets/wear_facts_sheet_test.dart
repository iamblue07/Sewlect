import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/features/admin/domain/enums/audit_role.dart';
import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';
import 'package:sewlect/features/admin/presentation/state/wear_labels.dart';
import 'package:sewlect/features/admin/presentation/widgets/wear_facts_sheet.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_admin.dart';
import '../../../../helpers/test_l10n.dart';

void main() {
  late FakeAdminWearFactsRepository wear;
  late ProviderContainer container;
  bool? result;

  Future<void> pumpSheet(
    WidgetTester tester, {
    FakeAdminWearFactsRepository? repository,
  }) async {
    usePhoneView(tester);
    wear = repository ?? FakeAdminWearFactsRepository();
    result = null;
    container = await testContainer(adminWearFacts: wear);
    await tester.pumpWidget(
      pageHarness(
        container,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async => result = await showWearFactsSheet(
                  context,
                  productId: 'product-1',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);
    await tester.tap(find.text('open'));
    await settleAssets(tester);
  }

  Finder chip(String label) => find.descendant(
    of: find.byType(SewlectSheet),
    matching: find.widgetWithText(SewlectChip, label),
  );

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(SewlectSheet), matching: find.text(text));

  bool selected(WidgetTester tester, String label) =>
      tester.widget<SewlectChip>(chip(label)).selected;

  Future<void> pick(WidgetTester tester, String label) async {
    await tester.ensureVisible(chip(label));
    await tester.pumpAndSettle();
    await tester.tap(chip(label));
    await tester.pumpAndSettle();
  }

  /// Picking a chip may scroll the sheet; goldens show it from the top.
  Future<void> toTop(WidgetTester tester) async {
    await tester.drag(
      find
          .descendant(
            of: find.byType(SewlectSheet),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, 800),
    );
    await tester.pumpAndSettle();
  }

  Finder primary(String label) => find.descendant(
    of: find.byType(SewlectSheet),
    matching: find.widgetWithText(SewlectButton, label),
  );

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<SewlectButton>(primary(label)).onPressed != null;

  group('loaded', () {
    testWidgets('names the piece, its kind and when it was profiled', (
      tester,
    ) async {
      await pumpSheet(tester);

      expect(inSheet('Navy shirt'), findsOneWidget);
      expect(
        inSheet('Shirts · ${testL10n.roleLabel(AuditRole.top)}'),
        findsOneWidget,
      );
      expect(
        inSheet(
          testL10n.wearFactsProfiledOn(
            DateFormat.yMMMd().format(DateTime.utc(2026, 12, 6, 12)),
          ),
        ),
        findsOneWidget,
      );
      expect(wear.reads, ['product-1']);
    });

    testWidgets('says a piece that was never profiled is not profiled', (
      tester,
    ) async {
      await pumpSheet(
        tester,
        repository: FakeAdminWearFactsRepository(
          testWearProfile(profiled: false),
        ),
      );

      expect(inSheet(testL10n.wearFactsNotProfiled), findsOneWidget);
    });

    testWidgets('lists the facts in order, each with its value chosen', (
      tester,
    ) async {
      await pumpSheet(tester);

      for (final attribute in [
        WearAttribute.warmth,
        WearAttribute.formalityLevel,
        WearAttribute.tradition,
        WearAttribute.patternLevel,
        WearAttribute.layerType,
      ]) {
        expect(inSheet(testL10n.wearAttributeLabel(attribute)), findsOneWidget);
      }
      expect(
        inSheet(testL10n.wearAttributeLabel(WearAttribute.garmentLength)),
        findsNothing,
      );
      expect(selected(tester, testL10n.wearValueLight), isTrue);
      expect(selected(tester, testL10n.wearValueHeavy), isFalse);
      expect(selected(tester, testL10n.wearValueSmart), isTrue);
      expect(selected(tester, testL10n.wearValuePlain), isTrue);
      expect(selected(tester, testL10n.wearValueCollared), isTrue);
    });

    testWidgets('tags every fact with where its value came from', (
      tester,
    ) async {
      await pumpSheet(tester);

      expect(inSheet(testL10n.wearSourceRule), findsNWidgets(2));
      expect(inSheet(testL10n.wearSourceJudge(87)), findsOneWidget);
      expect(inSheet(testL10n.wearSourceKeyword), findsOneWidget);
      expect(inSheet(testL10n.wearSourceManual), findsOneWidget);
    });

    testWidgets('has nothing to save until a fact is changed', (tester) async {
      await pumpSheet(tester);

      expect(primary(testL10n.wearFactsSave(0)), findsOneWidget);
      expect(enabled(tester, testL10n.wearFactsSave(0)), isFalse);
    });
  });

  group('picking', () {
    testWidgets('a new value counts as a change and is tagged Manual', (
      tester,
    ) async {
      await pumpSheet(tester);

      await pick(tester, testL10n.wearValueHeavy);

      expect(selected(tester, testL10n.wearValueHeavy), isTrue);
      expect(selected(tester, testL10n.wearValueLight), isFalse);
      expect(inSheet(testL10n.wearSourceManual), findsNWidgets(2));
      expect(primary(testL10n.wearFactsSave(1)), findsOneWidget);
      expect(enabled(tester, testL10n.wearFactsSave(1)), isTrue);
      expect(wear.saved, isEmpty);
    });

    testWidgets('picking the stored value again takes the change back', (
      tester,
    ) async {
      await pumpSheet(tester);
      await pick(tester, testL10n.wearValueHeavy);

      await pick(tester, testL10n.wearValueLight);

      expect(primary(testL10n.wearFactsSave(0)), findsOneWidget);
      expect(inSheet(testL10n.wearSourceManual), findsOneWidget);
    });

    testWidgets('changes count one per fact', (tester) async {
      await pumpSheet(tester);

      await pick(tester, testL10n.wearValueHeavy);
      await pick(tester, testL10n.wearValueMedium);
      await pick(tester, testL10n.wearValueFormal);

      expect(primary(testL10n.wearFactsSave(2)), findsOneWidget);
    });
  });

  group('saving', () {
    testWidgets('sends only the changed facts, then closes with a toast', (
      tester,
    ) async {
      await pumpSheet(tester);
      await pick(tester, testL10n.wearValueHeavy);
      await pick(tester, testL10n.wearValueFormal);

      await tester.tap(primary(testL10n.wearFactsSave(2)));
      await settleAssets(tester);

      expect(wear.saved, hasLength(1));
      expect(wear.saved.single.$1, 'product-1');
      expect(wear.saved.single.$2, {
        WearAttribute.warmth: 'HEAVY',
        WearAttribute.formalityLevel: 'FORMAL',
      });
      expect(find.byType(SewlectSheet), findsNothing);
      expect(result, isTrue);
      final toast = container.read(toastControllerProvider).single;
      expect(toast.message(testL10n), testL10n.wearFactsSaved);
      expect(toast.tone, ToastTone.info);
    });

    testWidgets('a refused value shows the reason in the sheet and keeps '
        'the picks', (tester) async {
      wear = FakeAdminWearFactsRepository()
        ..saveFailure = const AppFailure.validation(
          message: 'COLLARED is not a layer type for this piece',
        );
      await pumpSheet(tester, repository: wear);
      await pick(tester, testL10n.wearValueBulky);

      await tester.tap(primary(testL10n.wearFactsSave(1)));
      await settleAssets(tester);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(
        inSheet('COLLARED is not a layer type for this piece'),
        findsOneWidget,
      );
      expect(selected(tester, testL10n.wearValueBulky), isTrue);
      expect(primary(testL10n.wearFactsSave(1)), findsOneWidget);
      expect(container.read(toastControllerProvider), isEmpty);
    });

    testWidgets('picking again clears the refusal', (tester) async {
      wear = FakeAdminWearFactsRepository()
        ..saveFailure = const AppFailure.validation(message: 'Refused');
      await pumpSheet(tester, repository: wear);
      await pick(tester, testL10n.wearValueBulky);
      await tester.tap(primary(testL10n.wearFactsSave(1)));
      await settleAssets(tester);
      expect(inSheet('Refused'), findsOneWidget);

      await pick(tester, testL10n.wearValueUnderlayer);

      expect(inSheet('Refused'), findsNothing);
    });

    testWidgets('another failure toasts and keeps the sheet and the picks', (
      tester,
    ) async {
      wear = FakeAdminWearFactsRepository()
        ..saveFailure = const AppFailure.network();
      await pumpSheet(tester, repository: wear);
      await pick(tester, testL10n.wearValueHeavy);

      await tester.tap(primary(testL10n.wearFactsSave(1)));
      await settleAssets(tester);

      expect(find.byType(SewlectSheet), findsOneWidget);
      expect(selected(tester, testL10n.wearValueHeavy), isTrue);
      expect(container.read(toastControllerProvider), hasLength(1));
      expect(
        container.read(toastControllerProvider).single.tone,
        ToastTone.error,
      );
      expect(result, isNull);
    });

    testWidgets('cancel closes without saving', (tester) async {
      await pumpSheet(tester);
      await pick(tester, testL10n.wearValueHeavy);

      await tester.tap(inSheet(testL10n.adminCancel));
      await settleAssets(tester);

      expect(find.byType(SewlectSheet), findsNothing);
      expect(wear.saved, isEmpty);
    });
  });

  group('loading and failing', () {
    testWidgets('shows skeletons while it loads, then the facts', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpSheet(
        tester,
        repository: FakeAdminWearFactsRepository()..gate = gate.future,
      );

      expect(inSheet(testL10n.wearFactsTitle), findsOneWidget);
      expect(find.byType(SewlectSkeleton), findsWidgets);
      expect(find.byType(SewlectChip), findsNothing);

      gate.complete();
      await settleAssets(tester);

      expect(find.byType(SewlectSkeleton), findsNothing);
      expect(inSheet('Navy shirt'), findsOneWidget);
    });

    testWidgets('a failed load shows the error with retry, which recovers', (
      tester,
    ) async {
      wear = FakeAdminWearFactsRepository()
        ..readFailure = const AppFailure.network();
      await pumpSheet(tester, repository: wear);

      expect(
        inSheet(const AppFailure.network().userMessage(testL10n)),
        findsOneWidget,
      );
      expect(find.text(testL10n.failureRetry), findsOneWidget);

      wear.readFailure = null;
      await tester.tap(find.text(testL10n.failureRetry));
      await settleAssets(tester);

      expect(inSheet('Navy shirt'), findsOneWidget);
    });
  });

  group('screen reader', () {
    testWidgets('every fact is a group named with where its value came from', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSheet(tester);

      expect(
        find.bySemanticsLabel(
          testL10n.wearFactGroupLabel(
            testL10n.wearAttributeLabel(WearAttribute.formalityLevel),
            testL10n.wearSpokenJudge(87),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          testL10n.wearFactGroupLabel(
            testL10n.wearAttributeLabel(WearAttribute.warmth),
            testL10n.wearSpokenRule,
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a picked value is announced as changed by hand', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSheet(tester);
      await pick(tester, testL10n.wearValueHeavy);

      expect(
        find.bySemanticsLabel(
          testL10n.wearFactGroupLabel(
            testL10n.wearAttributeLabel(WearAttribute.warmth),
            testL10n.wearSpokenPending,
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  group('goldens', () {
    testWidgets('loaded', tags: goldenTag, (tester) async {
      await pumpSheet(tester);

      await expectScreenGolden('wear_facts_loaded');
    });

    testWidgets('two changes waiting', tags: goldenTag, (tester) async {
      await pumpSheet(tester);
      await pick(tester, testL10n.wearValueHeavy);
      await pick(tester, testL10n.wearValueFormal);
      await toTop(tester);

      await expectScreenGolden('wear_facts_pending');
    });

    testWidgets('a refused value', tags: goldenTag, (tester) async {
      wear = FakeAdminWearFactsRepository()
        ..saveFailure = const AppFailure.validation(
          message: 'BULKY is not a layer type for this piece',
        );
      await pumpSheet(tester, repository: wear);
      await pick(tester, testL10n.wearValueBulky);
      await tester.tap(primary(testL10n.wearFactsSave(1)));
      await settleAssets(tester);
      await toTop(tester);

      await expectScreenGolden('wear_facts_refused');
    });

    testWidgets('loading', tags: goldenTag, (tester) async {
      await pumpSheet(
        tester,
        repository: FakeAdminWearFactsRepository()
          ..gate = Completer<void>().future,
      );

      await expectScreenGolden('wear_facts_loading');
    });

    testWidgets('failed', tags: goldenTag, (tester) async {
      await pumpSheet(
        tester,
        repository: FakeAdminWearFactsRepository()
          ..readFailure = const AppFailure.network(),
      );

      await expectScreenGolden('wear_facts_error');
    });
  });
}
