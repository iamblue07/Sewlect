import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/features/social/social.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/fake_interaction_repository.dart';
import '../../../../helpers/outfit_fixtures.dart';

void main() {
  late FakeInteractionRepository interactions;
  late ProviderContainer container;
  late Map<String, Engagement> engagements;
  late Provider<EngagementToggler> togglerProvider;

  setUp(() async {
    interactions = FakeInteractionRepository();
    container = await testContainer(interactions: interactions);
    engagements = {'a': testEngagement, 'b': testEngagement};
    togglerProvider = Provider(
      (ref) => EngagementToggler(
        ref: ref,
        read: (id) => engagements[id],
        write: (id, change) {
          final current = engagements[id];
          if (current != null) {
            engagements[id] = change(current);
          }
        },
      ),
    );
  });

  EngagementToggler toggler() => container.read(togglerProvider);

  Future<void> like(String id) => toggler().toggle(id, EngagementToggle.like);

  Future<void> save(String id) => toggler().toggle(id, EngagementToggle.save);

  test('a like flips at once and the server like fields win', () async {
    final answer = Completer<Engagement>();
    interactions.likeHandler = (_, {required liked}) => answer.future;

    final call = like('a');

    expect(
      engagements['a'],
      const Engagement(
        likeCount: 13,
        likedByViewer: true,
        savedByViewer: false,
      ),
    );

    answer.complete(
      const Engagement(
        likeCount: 20,
        likedByViewer: true,
        savedByViewer: false,
      ),
    );
    await call;

    expect(engagements['a']?.likeCount, 20);
    expect(engagements['a']?.likedByViewer, isTrue);
    expect(engagements['b'], testEngagement);
    expect(interactions.calls, [('a', 'like', true)]);
  });

  test('an unlike takes the count down by one', () async {
    await like('a');
    interactions.likeHandler = (_, {required liked}) async => const Engagement(
      likeCount: 12,
      likedByViewer: false,
      savedByViewer: false,
    );

    await like('a');

    expect(engagements['a']?.likedByViewer, isFalse);
    expect(engagements['a']?.likeCount, 12);
    expect(interactions.calls.last, ('a', 'like', false));
  });

  test('a save flips the flag and leaves the count alone', () async {
    final answer = Completer<Engagement>();
    interactions.saveHandler = (_, {required saved}) => answer.future;

    final call = save('a');

    expect(engagements['a']?.savedByViewer, isTrue);
    expect(engagements['a']?.likeCount, 12);

    answer.complete(
      const Engagement(
        likeCount: 12,
        likedByViewer: false,
        savedByViewer: true,
      ),
    );
    await call;

    expect(engagements['a']?.savedByViewer, isTrue);
    expect(interactions.calls, [('a', 'save', true)]);
  });

  test('a failure restores the engagement and shows a toast', () async {
    interactions.likeHandler = (_, {required liked}) async =>
        throw const AppFailure.network(correlationId: 'corr-1');

    await like('a');

    expect(engagements['a'], testEngagement);
    final toasts = container.read(toastControllerProvider);
    expect(toasts, hasLength(1));
    expect(toasts.single.tone, ToastTone.error);
    expect(toasts.single.correlationId, 'corr-1');
  });

  test('a failed like leaves a successful save in place', () async {
    final answer = Completer<Engagement>();
    interactions.likeHandler = (_, {required liked}) => answer.future;

    final liking = like('a');
    await save('a');
    answer.completeError(const AppFailure.network());
    await liking;

    expect(engagements['a']?.likedByViewer, isFalse);
    expect(engagements['a']?.likeCount, 12);
    expect(engagements['a']?.savedByViewer, isTrue);
  });

  test('a second tap on the same toggle in flight is ignored', () async {
    final answer = Completer<Engagement>();
    interactions.likeHandler = (_, {required liked}) => answer.future;

    final first = like('a');
    final second = like('a');

    expect(interactions.calls, [('a', 'like', true)]);
    expect(engagements['a']?.likeCount, 13);

    answer.complete(
      const Engagement(
        likeCount: 13,
        likedByViewer: true,
        savedByViewer: false,
      ),
    );
    await Future.wait([first, second]);

    expect(interactions.calls, hasLength(1));
  });

  test('like and save on the same outfit do not block each other', () async {
    final answer = Completer<Engagement>();
    interactions.likeHandler = (_, {required liked}) => answer.future;

    final liking = like('a');
    await save('a');

    expect(interactions.calls, [('a', 'like', true), ('a', 'save', true)]);

    answer.complete(
      const Engagement(likeCount: 13, likedByViewer: true, savedByViewer: true),
    );
    await liking;
  });

  test('a like answer with a stale save flag keeps the save on', () async {
    final answer = Completer<Engagement>();
    interactions.likeHandler = (_, {required liked}) => answer.future;

    final liking = like('a');
    await save('a');
    expect(engagements['a']?.savedByViewer, isTrue);

    answer.complete(
      const Engagement(
        likeCount: 13,
        likedByViewer: true,
        savedByViewer: false,
      ),
    );
    await liking;

    expect(engagements['a']?.likedByViewer, isTrue);
    expect(engagements['a']?.likeCount, 13);
    expect(engagements['a']?.savedByViewer, isTrue);
  });

  test('a save answer with a stale like flag keeps the like on', () async {
    final answer = Completer<Engagement>();
    interactions.saveHandler = (_, {required saved}) => answer.future;

    final saving = save('a');
    await like('a');
    expect(engagements['a']?.likedByViewer, isTrue);

    answer.complete(
      const Engagement(
        likeCount: 12,
        likedByViewer: false,
        savedByViewer: true,
      ),
    );
    await saving;

    expect(engagements['a']?.savedByViewer, isTrue);
    expect(engagements['a']?.likedByViewer, isTrue);
    expect(engagements['a']?.likeCount, 13);
  });

  test('an unknown outfit is ignored', () async {
    await like('missing');

    expect(interactions.calls, isEmpty);
  });
}
