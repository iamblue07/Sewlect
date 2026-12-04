import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';

void main() {
  test('the text is trimmed', () {
    expect(SearchPrompt.tryParse('  black jeans \n')?.value, 'black jeans');
  });

  test('an empty or blank prompt cannot be sent', () {
    expect(SearchPrompt.tryParse(''), isNull);
    expect(SearchPrompt.tryParse('   \n'), isNull);
  });

  test('the limit is 1000 characters after trimming', () {
    final longest = 'a' * SearchPrompt.maxLength;

    expect(SearchPrompt.tryParse('  $longest  ')?.value, longest);
    expect(SearchPrompt.tryParse('${longest}a'), isNull);
  });
}
