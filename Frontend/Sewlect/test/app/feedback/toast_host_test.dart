import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/feedback/toast_host.dart';
import 'package:sewlect/app/shell/nav_bar_presence.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/feedback/toast_action.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

import '../../helpers/test_l10n.dart';

void main() {
  const toastSpec = ToastSpec();
  const settle = Duration(milliseconds: 600);

  late ProviderContainer container;

  ToastController toasts() => container.read(toastControllerProvider.notifier);

  Future<void> pumpHost(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    container = ProviderContainer.test();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildSewlectThemeData(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: disableAnimations),
            child: LightField(
              child: BackdropGroup(child: ToastHost(child: child!)),
            ),
          ),
          home: const SizedBox.expand(),
        ),
      ),
    );
  }

  Future<void> settleAfter(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(settle);
  }

  Future<void> show(WidgetTester tester, void Function() action) async {
    action();
    await settleAfter(tester);
  }

  testWidgets('shows one toast at a time, in order', (tester) async {
    await pumpHost(tester);
    await show(tester, () {
      toasts()
        ..show((_) => 'First')
        ..show((_) => 'Second');
    });

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsNothing);

    await tester.pump(toastSpec.infoDisplay);
    await tester.pump(settle);
    await tester.pump();

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('sits above the safe area only on a screen without a nav bar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 40);
    addTearDown(tester.view.reset);
    await pumpHost(tester);
    await show(tester, () => toasts().show((_) => 'Saved'));

    final context = tester.element(find.byType(ToastHost));
    final viewBottom = tester.getBottomLeft(find.byType(ToastHost)).dy;
    final toastBottom = tester.getBottomLeft(find.byType(SewlectToast)).dy;

    expect(
      viewBottom - toastBottom,
      closeTo(
        MediaQuery.paddingOf(context).bottom + toastSpec.screenGap,
        0.001,
      ),
    );
  });

  testWidgets('sits above the nav footprint and the safe area with a nav bar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 40);
    addTearDown(tester.view.reset);
    await pumpHost(tester);
    container.read(navBarPresenceProvider.notifier).show(visible: true);
    await show(tester, () => toasts().show((_) => 'Saved'));

    final context = tester.element(find.byType(ToastHost));
    final viewBottom = tester.getBottomLeft(find.byType(ToastHost)).dy;
    final toastBottom = tester.getBottomLeft(find.byType(SewlectToast)).dy;

    expect(
      viewBottom - toastBottom,
      closeTo(
        MediaQuery.paddingOf(context).bottom +
            GlassNavBar.footprintOf(context) +
            toastSpec.screenGap,
        0.001,
      ),
    );
  });

  testWidgets('a toast asked for at the top sits under the status bar', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);
    await pumpHost(tester);
    await show(tester, () => toasts().show((_) => 'Applied', atTop: true));

    final context = tester.element(find.byType(ToastHost));

    expect(
      tester.getTopLeft(find.byType(SewlectToast)).dy,
      closeTo(MediaQuery.paddingOf(context).top + toastSpec.screenGap, 0.001),
    );
  });

  testWidgets('errors stay longer than info toasts', (tester) async {
    await pumpHost(tester);
    await show(tester, () => toasts().showFailure(const AppFailure.network()));

    await tester.pump(toastSpec.infoDisplay + settle);
    expect(find.byType(SewlectToast), findsOneWidget);

    await tester.pump(toastSpec.errorDisplay - toastSpec.infoDisplay);
    await tester.pump(settle);
    await tester.pump();
    expect(find.byType(SewlectToast), findsNothing);
    expect(container.read(toastControllerProvider), isEmpty);
  });

  testWidgets('never dismisses while the details are open', (tester) async {
    await pumpHost(tester);
    await show(
      tester,
      () => toasts().showFailure(
        const AppFailure.upstream(correlationId: 'corr-123'),
      ),
    );

    await tester.tap(find.text(testL10n.toastDetails));
    await settleAfter(tester);
    expect(find.text(testL10n.toastReference('corr-123')), findsOneWidget);

    await tester.pump(toastSpec.errorDisplay * 3);
    expect(find.byType(SewlectToast), findsOneWidget);

    await tester.tap(find.text(testL10n.toastHideDetails));
    await settleAfter(tester);
    expect(find.text(testL10n.toastReference('corr-123')), findsNothing);

    await tester.pump(toastSpec.errorDisplay);
    await tester.pump(settle);
    await tester.pump();
    expect(find.byType(SewlectToast), findsNothing);
  });

  testWidgets('copies the correlation id and confirms it', (tester) async {
    final clipboard = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpHost(tester);
    await show(
      tester,
      () => toasts().showFailure(
        const AppFailure.upstream(correlationId: 'corr-123'),
      ),
    );

    await tester.tap(find.text(testL10n.toastDetails));
    await settleAfter(tester);
    await tester.tap(find.text(testL10n.toastCopy));
    await tester.pump();

    expect(clipboard, [
      {'text': 'corr-123'},
    ]);
    expect(find.text(testL10n.toastCopied), findsOneWidget);
  });

  testWidgets('toasts without a correlation id have no details', (
    tester,
  ) async {
    await pumpHost(tester);
    await show(tester, () => toasts().showFailure(const AppFailure.network()));

    expect(
      find.text(const AppFailure.network().userMessage(testL10n)),
      findsOneWidget,
    );
    expect(find.text(testL10n.toastDetails), findsNothing);
  });

  testWidgets('an action runs its callback and closes the toast', (
    tester,
  ) async {
    var undone = 0;
    await pumpHost(tester);
    await show(
      tester,
      () => toasts().show(
        (_) => 'Outfit updated',
        action: ToastAction(label: (_) => 'Undo', onPressed: () => undone++),
      ),
    );

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(settle);
    await tester.pump();

    expect(undone, 1);
    expect(find.byType(SewlectToast), findsNothing);
    expect(container.read(toastControllerProvider), isEmpty);
  });

  testWidgets('a toast with an action stays longer than an info toast', (
    tester,
  ) async {
    await pumpHost(tester);
    await show(
      tester,
      () => toasts().show(
        (_) => 'Outfit updated',
        action: ToastAction(label: (_) => 'Undo', onPressed: () {}),
      ),
    );

    await tester.pump(toastSpec.infoDisplay + settle);
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(toastSpec.actionDisplay - toastSpec.infoDisplay);
    await tester.pump(settle);
    await tester.pump();
    expect(find.byType(SewlectToast), findsNothing);
  });

  testWidgets('swiping it away dismisses it', (tester) async {
    await pumpHost(tester);
    await show(tester, () => toasts().show((_) => 'Saved'));

    await tester.drag(find.byType(SewlectToast), const Offset(500, 0));
    await tester.pumpAndSettle();

    expect(find.byType(SewlectToast), findsNothing);
    expect(container.read(toastControllerProvider), isEmpty);
  });

  testWidgets('announces the message to screen readers', (tester) async {
    await pumpHost(tester);
    await show(tester, () => toasts().show((_) => 'Saved to your looks'));

    expect(
      tester.takeAnnouncements().map((announcement) => announcement.message),
      contains('Saved to your looks'),
    );
  });

  Finder aboveToast(Type type) =>
      find.ancestor(of: find.byType(SewlectToast), matching: find.byType(type));

  bool slidesIn(WidgetTester tester) => tester
      .widgetList<SlideTransition>(aboveToast(SlideTransition))
      .any((slide) => slide.position.value == Offset(0, toastSpec.enterOffset));

  double opacityOf(WidgetTester tester) => tester
      .widget<FadeTransition>(aboveToast(FadeTransition).first)
      .opacity
      .value;

  testWidgets('slides and fades in', (tester) async {
    await pumpHost(tester);
    toasts().show((_) => 'Saved');
    await tester.pump();

    expect(slidesIn(tester), isTrue);
    expect(opacityOf(tester), 0);

    await tester.pump(settle);
    expect(opacityOf(tester), 1);
  });

  testWidgets('only fades under reduced motion', (tester) async {
    await pumpHost(tester, disableAnimations: true);
    toasts().show((_) => 'Saved');
    await tester.pump();

    expect(slidesIn(tester), isFalse);
    expect(opacityOf(tester), 0);

    await tester.pump(settle);
    expect(opacityOf(tester), 1);
  });
}
