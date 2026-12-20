import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/stylist/data/repositories/api_stylist_repository.dart';
import 'package:sewlect/features/stylist/domain/enums/conversation_status.dart';
import 'package:sewlect/features/stylist/domain/enums/message_role.dart';
import 'package:sewlect/features/stylist/domain/enums/search_status.dart';
import 'package:sewlect_api/sewlect_api.dart';

import '../../../../helpers/fake_http_adapter.dart';

void main() {
  const base = '/api/v1/stylist/conversations';
  const created = '2026-12-03T10:00:00Z';

  Map<String, Object?> message(
    String id, {
    String role = 'ASSISTANT',
    String content = 'How formal?',
    Map<String, Object?>? proposal,
  }) => {
    'messageId': id,
    'sequence': 1,
    'role': role,
    'content': content,
    'proposal': ?proposal,
    'createdAt': created,
  };

  Map<String, Object?> turn({bool withUser = true}) => {
    'conversationId': 'c1',
    'status': 'OPEN',
    'userTurnsRemaining': 14,
    if (withUser)
      'userMessage': message('m0', role: 'USER', content: 'A wedding'),
    'assistantMessage': message(
      'm1',
      proposal: {'title': 'Garden wedding', 'summary': 'Light and relaxed.'},
    ),
  };

  const summary = {
    'conversationId': 'c1',
    'title': 'Garden wedding',
    'status': 'EXECUTING',
    'createdAt': created,
    'updatedAt': created,
  };

  const outfit = {
    'outfitId': 'outfit-1',
    'compatibilityBreakdown': {
      'colorScore': 0.9,
      'layeringScore': 0.8,
      'structuredScore': 0.7,
      'embeddingScore': 0.6,
      'finalScore': 0.88,
    },
    'totalPrice': 120,
    'items': [
      {
        'itemId': 'item-1',
        'productId': 'p1',
        'imageUrl': 'https://img.test/p1.jpg',
        'basePrice': 40,
        'slot': 'TOP',
        'removable': false,
        'available': true,
      },
    ],
    'engagement': {
      'likeCount': 3,
      'likedByViewer': false,
      'savedByViewer': true,
    },
  };

  late FakeHttpAdapter adapter;
  late ApiStylistRepository repository;

  setUp(() {
    adapter = FakeHttpAdapter((_) async => FakeHttpAdapter.json(200, turn()));
    final api = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = adapter;
    repository = ApiStylistRepository(client: StylistClient(api));
  });

  void respond(int status, Object? body) =>
      adapter.handler = (_) async => FakeHttpAdapter.json(status, body);

  void expectCall(String method, String path, [Object? body]) {
    final request = adapter.requests.single;
    expect(request.method, method);
    expect(request.path, path);
    if (body != null) {
      expect(jsonDecode(request.data as String), body);
    }
  }

  test('start posts the first message and maps the turn', () async {
    respond(201, turn());

    final result = await repository.start('A wedding');

    expectCall('POST', base, {'message': 'A wedding'});
    expect(result.conversationId, 'c1');
    expect(result.turnsLeft, 14);
    expect(result.userMessage?.role, MessageRole.user);
    expect(result.reply.role, MessageRole.assistant);
    expect(result.reply.proposal?.title, 'Garden wedding');
    expect(result.reply.proposal?.summary, 'Light and relaxed.');
  });

  test('send posts the content', () async {
    await repository.send('c1', 'Outdoors');

    expectCall('POST', '$base/c1/messages', {'content': 'Outdoors'});
  });

  test('a requested plan has no user message', () async {
    respond(200, turn(withUser: false));

    final result = await repository.requestPlan('c1');

    expectCall('POST', '$base/c1/proposal');
    expect(result.userMessage, isNull);
  });

  test('confirm posts the message id', () async {
    respond(202, summary);

    final result = await repository.confirm('c1', 'm1');

    expectCall('POST', '$base/c1/confirm', {'messageId': 'm1'});
    expect(result.status, ConversationStatus.executing);
    expect(result.title, 'Garden wedding');
  });

  test('results map searches in order, a failed one included', () async {
    Map<String, Object?> search(int position, String status) => {
      'searchId': 's$position',
      'position': position,
      'title': 'Search $position',
      'matchProfile': position == 0,
      'status': status,
      'outfits': status == 'FAILED' ? <Object>[] : [outfit],
    };
    respond(200, {
      'conversationId': 'c1',
      'status': 'COMPLETE',
      'searches': [search(1, 'FAILED'), search(0, 'SUCCEEDED')],
    });

    final result = await repository.results('c1');

    expectCall('GET', '$base/c1/results');
    expect(result.status, ConversationStatus.complete);
    expect(result.searches.map((s) => s.position), [0, 1]);
    expect(result.searches.first.forSomeoneElse, isFalse);
    expect(result.searches.last.forSomeoneElse, isTrue);
    expect(result.searches.last.status, SearchStatus.failed);
    expect(result.outfits.single.outfitId, 'outfit-1');
    expect(result.outfits.single.engagement.savedByViewer, isTrue);
  });

  test('a conversation maps its messages', () async {
    respond(200, {
      'conversationId': 'c1',
      'status': 'COMPLETE',
      'userTurnsRemaining': 11,
      'messages': [message('m0', role: 'USER'), message('m1')],
      'createdAt': created,
      'updatedAt': created,
      'completedAt': created,
    });

    final result = await repository.conversation('c1');

    expectCall('GET', '$base/c1');
    expect(result.title, isNull);
    expect(result.status, ConversationStatus.complete);
    expect(result.turnsLeft, 11);
    expect(result.messages.map((m) => m.id), ['m0', 'm1']);
    expect(result.completedAt, DateTime.utc(2026, 12, 3, 10));
  });

  test('history pages by number', () async {
    respond(200, {
      'items': [summary],
      'page': 1,
      'size': 20,
      'totalElements': 41,
      'totalPages': 3,
    });

    final result = await repository.history(pageIndex: 1, size: 20);

    expectCall('GET', base);
    expect(adapter.requests.single.queryParameters, {'page': 1, 'size': 20});
    expect(result.items.single.id, 'c1');
    expect(result.pageIndex, 1);
    expect(result.totalCount, 41);
    expect(result.hasMore, isTrue);
  });

  test('delete deletes the conversation', () async {
    respond(204, null);

    await repository.delete('c1');

    expectCall('DELETE', '$base/c1');
  });

  test('the pause end is read from the status', () async {
    respond(200, {'pausedUntil': created});

    final result = await repository.pausedUntil();

    expectCall('GET', '/api/v1/stylist/status');
    expect(result, DateTime.utc(2026, 12, 3, 10));
  });

  test('no pause maps to null', () async {
    respond(200, <String, Object?>{'pausedUntil': null});

    expect(await repository.pausedUntil(), isNull);
  });

  test('failures map to AppFailure and are not retried', () async {
    adapter.handler = (_) async => FakeHttpAdapter.errorBody(422);

    await expectLater(
      repository.send('c1', 'Tell me a joke'),
      throwsA(isA<ContentBlockedFailure>()),
    );
    expect(adapter.requests, hasLength(1));
  });
}
