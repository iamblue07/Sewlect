import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';
import 'package:sewlect/features/auth/domain/models/password.dart';

void main() {
  group('length in characters', () {
    test('7 characters are too short', () {
      expect(Password.validate('1234567'), PasswordIssue.tooShort);
    });

    test('8 characters are enough', () {
      expect(Password.validate('12345678'), isNull);
    });

    test('an empty password is too short', () {
      expect(Password.validate(''), PasswordIssue.tooShort);
    });

    test('a blank password is too short', () {
      expect(Password.validate('         '), PasswordIssue.tooShort);
    });

    test('7 accented characters are too short despite 14 bytes', () {
      const accented = 'ééééééé';
      expect(utf8.encode(accented), hasLength(14));
      expect(Password.validate(accented), PasswordIssue.tooShort);
    });

    test('an emoji counts as two characters, as on the backend', () {
      const withEmoji = '123456😀';
      expect(withEmoji.length, 8);
      expect(Password.validate(withEmoji), isNull);
    });
  });

  group('length in UTF-8 bytes', () {
    test('72 ASCII bytes are allowed', () {
      expect(Password.validate('a' * 72), isNull);
    });

    test('73 ASCII bytes are too long', () {
      expect(Password.validate('a' * 73), PasswordIssue.tooLong);
    });

    test('36 accented characters are 72 bytes and allowed', () {
      expect(Password.validate('é' * 36), isNull);
    });

    test('37 accented characters are 74 bytes and too long', () {
      expect(Password.validate('é' * 37), PasswordIssue.tooLong);
    });

    test('18 emoji are 72 bytes and allowed', () {
      expect(Password.validate('😀' * 18), isNull);
    });

    test('19 emoji are 76 bytes and too long', () {
      expect(Password.validate('😀' * 19), PasswordIssue.tooLong);
    });
  });

  test('a valid input keeps its exact value', () {
    expect(Password(' spaced pass ').value, ' spaced pass ');
  });

  test('an invalid input cannot become a password', () {
    expect(() => Password('short'), throwsArgumentError);
  });

  test('the value never appears in toString', () {
    expect(Password('secret-pass').toString(), isNot(contains('secret')));
  });
}
