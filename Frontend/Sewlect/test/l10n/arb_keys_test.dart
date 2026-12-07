import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final arb = jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  ) as Map<String, Object?>;
  final keys = arb.keys.where((key) => !key.startsWith('@')).toSet();

  test('every ARB key is used in lib/', () {
    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where(
          (file) => !file.uri.pathSegments.last.startsWith('app_localizations'),
        )
        .map((file) => file.readAsStringSync())
        .join('\n');

    final unused = [
      for (final key in keys)
        // `l10n.key`, or the bare `key` inside an extension on the class.
        if (!RegExp('\\b$key\\b').hasMatch(source)) key,
    ];

    expect(unused, isEmpty, reason: 'unused ARB keys');
  });

  test('every ARB key has a description', () {
    final missing = keys.where(
      (key) => switch (arb['@$key']) {
        {'description': final String description} => description.isEmpty,
        _ => true,
      },
    );

    expect(missing, isEmpty, reason: 'keys without a description');
  });

  test('the generated localizations match the ARB exactly', () {
    final generated = File('lib/l10n/app_localizations.dart')
        .readAsStringSync();
    final members = RegExp(
      r'^\s+String (?:get )?(\w+)[;(]',
      multiLine: true,
    ).allMatches(generated).map((match) => match[1]!).toSet();

    expect(members.difference(keys), isEmpty, reason: 'stale generated keys');
    expect(keys.difference(members), isEmpty, reason: 'keys not generated');
  });
}
