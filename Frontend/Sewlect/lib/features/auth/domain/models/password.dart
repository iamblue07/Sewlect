import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';

part 'password.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class Password with _$Password {
  factory(String input) {
    if (validate(input) case final issue?) {
      throw ArgumentError(issue.name, 'input');
    }
    return Password._valid(value: input);
  }

  const factory _valid({required String value}) = _Password;

  const new _();

  static const minLength = 8;
  static const maxBytes = 72;

  static PasswordIssue? validate(String input) {
    if (input.length < minLength || input.trim().isEmpty) {
      return PasswordIssue.tooShort;
    }
    if (utf8.encode(input).length > maxBytes) {
      return PasswordIssue.tooLong;
    }
    return null;
  }

  @override
  String toString() => 'Password(***)';
}
