import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/outfit/domain/models/refine_prompt.dart';
import 'package:sewlect/features/profile/domain/models/display_name.dart';
import 'package:sewlect/features/stylist/domain/models/message_draft.dart';

/// The app's input limits against the API's own, from the committed OpenAPI
/// snapshot the client is generated from.
void main() {
  final schemas =
      ((jsonDecode(
                File('packages/sewlect_api/openapi/sewlect-api.json')
                    .readAsStringSync(),
              ) as Map<String, Object?>)['components']!
              as Map<String, Object?>)['schemas']!
          as Map<String, Object?>;

  Object? maxLengthOf(String schema, String field) {
    final properties =
        (schemas[schema]! as Map<String, Object?>)['properties']!
            as Map<String, Object?>;
    return (properties[field]! as Map<String, Object?>)['maxLength'];
  }

  test('the search prompt', () {
    expect(
      maxLengthOf('PromptGenerationRequest', 'prompt'),
      SearchPrompt.maxLength,
    );
  });

  test('the refine prompt', () {
    expect(
      maxLengthOf('PromptRefinementRequest', 'prompt'),
      RefinePrompt.maxLength,
    );
  });

  test('the display name', () {
    expect(
      maxLengthOf('UserProfileUpdateRequest', 'displayName'),
      DisplayName.maxLength,
    );
  });

  test('a stylist message', () {
    expect(
      maxLengthOf('SendMessageRequest', 'content'),
      MessageDraft.maxLength,
    );
    expect(
      maxLengthOf('StartConversationRequest', 'message'),
      MessageDraft.maxLength,
    );
  });
}
