import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/outfit/outfit.dart';

void main() {
  group('RefinePrompt', () {
    test('trims the text', () {
      expect(RefinePrompt('  a darker coat \n').value, 'a darker coat');
    });

    test('an empty or whitespace-only text is invalid', () {
      expect(RefinePrompt.validate(''), RefinePromptIssue.empty);
      expect(RefinePrompt.validate(' \n\t '), RefinePromptIssue.empty);
      expect(() => RefinePrompt('   '), throwsArgumentError);
    });

    test('1000 characters are valid and 1001 are not', () {
      expect(RefinePrompt.validate('a' * 1000), isNull);
      expect(RefinePrompt('a' * 1000).value, hasLength(1000));
      expect(RefinePrompt.validate('a' * 1001), RefinePromptIssue.tooLong);
      expect(() => RefinePrompt('a' * 1001), throwsArgumentError);
    });

    test('the limit applies after trimming', () {
      expect(RefinePrompt.validate('  ${'a' * 1000}  '), isNull);
    });

    test('equal texts are equal prompts', () {
      expect(RefinePrompt(' blue '), RefinePrompt('blue'));
    });
  });
}
