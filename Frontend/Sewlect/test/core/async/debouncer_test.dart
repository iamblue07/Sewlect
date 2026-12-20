import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/async/debouncer.dart';

void main() {
  const delay = Duration(milliseconds: 300);

  test('a burst runs only its last action, once the delay passed', () {
    fakeAsync((async) {
      final debouncer = Debouncer(delay);
      final ran = <int>[];

      for (var i = 0; i < 4; i++) {
        debouncer.run(() => ran.add(i));
        async.elapse(const Duration(milliseconds: 100));
      }
      expect(ran, isEmpty);

      async.elapse(delay);
      expect(ran, [3]);

      async.elapse(delay * 3);
      expect(ran, [3]);
    });
  });

  test('cancel drops the waiting action, and a later one still runs', () {
    fakeAsync((async) {
      final debouncer = Debouncer(delay);
      final ran = <String>[];

      debouncer
        ..run(() => ran.add('first'))
        ..cancel();
      async.elapse(delay * 2);
      expect(ran, isEmpty);

      debouncer.run(() => ran.add('second'));
      async.elapse(delay);
      expect(ran, ['second']);
    });
  });

  test('dispose drops the waiting action and every later one', () {
    fakeAsync((async) {
      final debouncer = Debouncer(delay);
      final ran = <String>[];

      debouncer
        ..run(() => ran.add('waiting'))
        ..dispose()
        ..run(() => ran.add('after'));
      async.elapse(delay * 2);

      expect(ran, isEmpty);
    });
  });
}
