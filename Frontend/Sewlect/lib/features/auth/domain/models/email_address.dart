import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/auth/domain/enums/email_issue.dart';

part 'email_address.freezed.dart';

@Freezed(
  copyWith: false,
  map: FreezedMapOptions.none,
  when: FreezedWhenOptions.none,
)
abstract class EmailAddress with _$EmailAddress {
  factory(String input) {
    final normalized = input.trim();
    if (validate(normalized) case final issue?) {
      throw ArgumentError.value(input, 'input', issue.name);
    }
    return EmailAddress._valid(value: normalized);
  }

  const factory _valid({required String value}) = _EmailAddress;

  static const maxLocalPartLength = 64;
  static const maxDomainLength = 255;

  static const _atom = r"[a-zA-Z0-9!#$%&'*+/=?^_`{|}~\u0080-￿-]+";
  static const _label =
      r'[a-zA-Z0-9\u0080-￿](?:[a-zA-Z0-9\u0080-￿-]*'
      r'[a-zA-Z0-9\u0080-￿])?';
  static final _localPart = RegExp('^$_atom(?:\\.$_atom)*\$');
  static final _domain = RegExp('^$_label(?:\\.$_label)*\$');

  static EmailIssue? validate(String input) {
    final email = input.trim();
    if (email.isEmpty) {
      return EmailIssue.empty;
    }
    final at = email.lastIndexOf('@');
    if (at <= 0 || at == email.length - 1) {
      return EmailIssue.invalidFormat;
    }
    final localPart = email.substring(0, at);
    final domain = email.substring(at + 1);
    final valid =
        localPart.length <= maxLocalPartLength &&
        domain.length <= maxDomainLength &&
        _localPart.hasMatch(localPart) &&
        _domain.hasMatch(domain);
    return valid ? null : EmailIssue.invalidFormat;
  }
}
