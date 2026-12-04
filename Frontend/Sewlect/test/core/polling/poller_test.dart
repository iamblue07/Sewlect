import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';
import 'package:sewlect/core/polling/poller.dart';

void main() {
  late ValueNotifier<bool> foreground;
  late Poller poller;
  late List<Duration> fetchedAt;
  late List<Object> events;
  late bool done;

  setUp(() {
    foreground = ValueNotifier(true);
    poller = Poller(foreground: foreground);
    fetchedAt = [];
    events = [];
    done = false;
  });

  tearDown(() => foreground.dispose());

  StreamSubscription<int> listen(
    FakeAsync async, {
    required PollCadence cadence,
    int terminalAt = -1,
    FutureOr<int> Function(int call)? respond,
  }) {
    final start = clock.now();
    var calls = 0;
    return poller
        .poll<int>(
          fetch: () async {
            fetchedAt.add(clock.now().difference(start));
            final call = calls++;
            return respond == null ? call : await respond(call);
          },
          isTerminal: (result) => result == terminalAt,
          cadence: cadence,
        )
        .listen(
          events.add,
          onError: (Object error) => events.add(error),
          onDone: () => done = true,
        );
  }

  test('emits each result until the terminal one', () {
    fakeAsync((async) {
      listen(async, cadence: PollCadence.tryOn, terminalAt: 3);
      async.elapse(const Duration(minutes: 1));

      expect(events, [0, 1, 2, 3]);
      expect(done, isTrue);
      expect(fetchedAt, hasLength(4));
    });
  });

  test('try-on polls every 3 s, then every 10 s after 1 minute', () {
    fakeAsync((async) {
      listen(async, cadence: PollCadence.tryOn);
      async.elapse(const Duration(minutes: 3));

      final gaps = [
        for (var i = 1; i < fetchedAt.length; i++)
          fetchedAt[i] - fetchedAt[i - 1],
      ];
      final early = gaps.takeWhile((gap) => gap == const Duration(seconds: 3));
      expect(early.length, 20);
      expect(
        gaps.skip(early.length),
        everyElement(const Duration(seconds: 10)),
      );
      expect(fetchedAt.first, Duration.zero);
    });
  });

  test('stylist results poll every 2 s for 30 s, then every 5 s', () {
    fakeAsync((async) {
      listen(async, cadence: PollCadence.stylistResults);
      async.elapse(const Duration(seconds: 50));

      expect(fetchedAt.take(16), [
        for (var s = 0; s <= 30; s += 2) Duration(seconds: s),
      ]);
      expect(fetchedAt.skip(16), [
        const Duration(seconds: 35),
        const Duration(seconds: 40),
        const Duration(seconds: 45),
        const Duration(seconds: 50),
      ]);
    });
  });

  test('pauses in the background and resumes at once on return', () {
    fakeAsync((async) {
      listen(async, cadence: PollCadence.tryOn);
      async.elapse(const Duration(seconds: 4));
      expect(fetchedAt, hasLength(2));

      foreground.value = false;
      async.elapse(const Duration(seconds: 60));
      expect(fetchedAt, hasLength(2));

      foreground.value = true;
      async.flushMicrotasks();
      expect(fetchedAt, hasLength(3));
      expect(fetchedAt.last, const Duration(seconds: 64));

      async.elapse(const Duration(seconds: 10));
      expect(fetchedAt, hasLength(4));
    });
  });

  test('a fetch that ends in the background waits for the return', () {
    fakeAsync((async) {
      listen(
        async,
        cadence: PollCadence.tryOn,
        respond: (call) async {
          await Future<void>.delayed(const Duration(seconds: 1));
          return call;
        },
      );
      foreground.value = false;
      async.elapse(const Duration(seconds: 30));
      expect(fetchedAt, hasLength(1));
      expect(events, [0]);

      foreground.value = true;
      async.flushMicrotasks();
      expect(fetchedAt, hasLength(2));
    });
  });

  test('stops when the listener goes away', () {
    fakeAsync((async) {
      final subscription = listen(async, cadence: PollCadence.tryOn);
      async.elapse(const Duration(seconds: 7));
      final count = fetchedAt.length;

      unawaited(subscription.cancel());
      async.elapse(const Duration(minutes: 5));
      foreground
        ..value = false
        ..value = true;
      async.flushMicrotasks();

      expect(fetchedAt, hasLength(count));
    });
  });

  test('network and unavailable failures keep polling', () {
    fakeAsync((async) {
      listen(
        async,
        cadence: PollCadence.tryOn,
        terminalAt: 3,
        respond: (call) => switch (call) {
          0 => throw const AppFailure.network(),
          1 => throw const AppFailure.unavailable(),
          _ => call,
        },
      );
      async.elapse(const Duration(seconds: 30));

      expect(events, [2, 3]);
      expect(done, isTrue);
      expect(fetchedAt, [
        Duration.zero,
        const Duration(seconds: 3),
        const Duration(seconds: 6),
        const Duration(seconds: 9),
      ]);
    });
  });

  test('any other failure stops the poller and surfaces it', () {
    fakeAsync((async) {
      listen(
        async,
        cadence: PollCadence.tryOn,
        respond: (call) => call == 1 ? throw const AppFailure.notFound() : call,
      );
      async.elapse(const Duration(minutes: 1));

      expect(events, [0, isA<NotFoundFailure>()]);
      expect(done, isTrue);
      expect(fetchedAt, hasLength(2));
    });
  });

  test('past the hard cap it stops with a timeout failure', () {
    fakeAsync((async) {
      listen(async, cadence: PollCadence.stylistResults);
      async.elapse(const Duration(minutes: 20));

      expect(events.last, isA<TimedOutFailure>());
      expect(done, isTrue);
      expect(fetchedAt.last, lessThan(PollCadence.stylistResults.hardCap));
    });
  });

  test('the hard caps sit just above the server job bounds', () {
    expect(PollCadence.tryOn.hardCap, greaterThan(const Duration(minutes: 15)));
    expect(
      PollCadence.stylistResults.hardCap,
      greaterThan(const Duration(minutes: 10)),
    );
  });
}
