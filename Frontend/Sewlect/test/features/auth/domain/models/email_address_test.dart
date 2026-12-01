import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/auth/domain/enums/email_issue.dart';
import 'package:sewlect/features/auth/domain/models/email_address.dart';

void main() {
  group('EmailAddress.validate', () {
    for (final valid in [
      'daniel@sewlect.app',
      'first.last+tag@sub.example.co.uk',
      "o'brien@example.com",
      'user@localhost',
      'josé@exämple.com',
      '  padded@example.com  ',
    ]) {
      test('accepts "$valid"', () {
        expect(EmailAddress.validate(valid), isNull);
      });
    }

    for (final empty in ['', '   ']) {
      test('reports "$empty" as empty', () {
        expect(EmailAddress.validate(empty), EmailIssue.empty);
      });
    }

    for (final invalid in [
      'plainaddress',
      '@example.com',
      'daniel@',
      'daniel@@example.com',
      'dan iel@example.com',
      '.daniel@example.com',
      'daniel.@example.com',
      'dan..iel@example.com',
      'daniel@example..com',
      'daniel@-example.com',
      'daniel@example.com-',
      'daniel@exa mple.com',
      '${'a' * 65}@example.com',
    ]) {
      test('reports "$invalid" as an invalid format', () {
        expect(EmailAddress.validate(invalid), EmailIssue.invalidFormat);
      });
    }
  });

  test('a valid input becomes a trimmed value', () {
    expect(EmailAddress('  daniel@sewlect.app ').value, 'daniel@sewlect.app');
  });

  test('an invalid input cannot become an email address', () {
    expect(() => EmailAddress('daniel@'), throwsArgumentError);
  });
}
