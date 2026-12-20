import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/polling/poll_cadence.dart';
import 'package:sewlect/core/polling/progress_polling.dart';

void main() {
  late ValueNotifier<bool> foreground;
  late List<Duration> fetchedAt;
  late List<int> results;
  late List<Object> errors;
  late DateTime begun;
  late ProgressPolling<int> polling;

  setUp(() {
    foreground = ValueNotifier(true);
    fetchedAt = [];
    results = [];
    errors = [];
  });

  tearDown(() {
    polling.stop();
    foreground.dispose();
  });

  /// [respond] gets the call number and how long the polling has run.
  void follow({
    required int Function(int call, Duration elapsed) respond,
    bool Function(int result)? isFinished,
  }) {
    begun = clock.now();
    var calls = 0;
    polling = ProgressPolling<int>(
      foreground: foreground,
      fetch: () async {
        final elapsed = clock.now().difference(begun);
        fetchedAt.add(elapsed);
        return respond(calls++, elapsed);
      },
      isFinished: isFinished ?? (_) => false,
      fingerprint: (result) => result,
      onResult: results.add,
      cadence: PollCadence.adminJobs,
      onError: errors.add,
    )..start();
  }

  List<Duration> gaps() => [
    for (var i = 1; i < fetchedAt.length; i++) fetchedAt[i] - fetchedAt[i - 1],
  ];

  test('polls every 2 s while the job moves', () {
    fakeAsync((async) {
      follow(respond: (call, _) => call);
      async.elapse(const Duration(seconds: 10));

      expect(fetchedAt, [
        for (var seconds = 0; seconds <= 10; seconds += 2)
          Duration(seconds: seconds),
      ]);
      expect(results, [0, 1, 2, 3, 4, 5]);
    });
  });

  test('backs off to every 10 s after a minute without a change', () {
    fakeAsync((async) {
      follow(respond: (_, _) => 5);
      async.elapse(const Duration(minutes: 3));

      expect(gaps().take(30), everyElement(const Duration(seconds: 2)));
      expect(gaps().skip(30), everyElement(const Duration(seconds: 10)));
    });
  });

  test('a change after the back off brings the fast cadence back', () {
    fakeAsync((async) {
      follow(
        respond: (_, elapsed) =>
            elapsed >= const Duration(seconds: 100) ? 2 : 1,
      );
      async.elapse(const Duration(seconds: 110));

      expect(fetchedAt.where((at) => at >= const Duration(seconds: 100)), [
        const Duration(seconds: 100),
        const Duration(seconds: 102),
        const Duration(seconds: 104),
        const Duration(seconds: 106),
        const Duration(seconds: 108),
        const Duration(seconds: 110),
      ]);
    });
  });

  test('stops by itself once the job is finished', () {
    fakeAsync((async) {
      follow(respond: (call, _) => call, isFinished: (result) => result == 2);
      async.elapse(const Duration(minutes: 1));

      expect(results, [0, 1, 2]);
      expect(fetchedAt, hasLength(3));
    });
  });

  test('stop ends the polling', () {
    fakeAsync((async) {
      follow(respond: (call, _) => call);
      async.elapse(const Duration(seconds: 4));
      polling.stop();
      final before = fetchedAt.length;
      async.elapse(const Duration(minutes: 1));

      expect(fetchedAt, hasLength(before));
      expect(polling.running, isFalse);
    });
  });

  test('does not poll in the background', () {
    fakeAsync((async) {
      foreground.value = false;
      follow(respond: (call, _) => call);
      async.elapse(const Duration(seconds: 30));

      expect(fetchedAt, isEmpty);

      foreground.value = true;
      async.elapse(const Duration(seconds: 1));

      expect(fetchedAt, hasLength(1));
    });
  });

  test('a network blip is retried without a word', () {
    fakeAsync((async) {
      follow(
        respond: (call, _) =>
            call == 0 ? throw const AppFailure.network() : call,
      );
      async.elapse(const Duration(seconds: 3));

      expect(results, [1]);
      expect(errors, isEmpty);
    });
  });

  test('a real failure is reported and ends the polling', () {
    fakeAsync((async) {
      follow(respond: (_, _) => throw const AppFailure.upstream());
      async.elapse(const Duration(seconds: 10));

      expect(errors, [isA<UpstreamFailure>()]);
      expect(fetchedAt, hasLength(1));
    });
  });
}
