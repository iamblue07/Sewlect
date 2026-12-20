import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The layer and styling rules, read from the source itself. A rule that
/// needs an exception names the file in [_allowed], with the reason.
void main() {
  final sources = [
    ..._dartFiles('lib'),
    ..._dartFiles('packages/sewlect_ui/lib'),
  ];

  test('domain code imports no data, presentation, Flutter, Dio or API', () {
    _expectNone('domain', [
      for (final source in sources)
        if (_featureLayer(source.path) == 'domain')
          for (final (line, uri) in source.imports)
            if (uri.contains('/data/') ||
                uri.contains('/presentation/') ||
                uri.startsWith('package:flutter/') ||
                uri.startsWith('package:dio/') ||
                uri.startsWith('package:sewlect_api/'))
              source.at(line),
    ]);
  });

  test('presentation imports only providers from data, and no API', () {
    _expectNone('presentation', [
      for (final source in sources)
        if (_featureLayer(source.path) == 'presentation')
          for (final (line, uri) in source.imports)
            if (uri.startsWith('package:sewlect_api/') ||
                (uri.contains('/data/') &&
                    !uri.endsWith('_provider.dart') &&
                    !uri.endsWith('_providers.dart')))
              source.at(line),
    ]);
  });

  test('features use each other only through their barrel files', () {
    final feature = RegExp(r'^package:sewlect/features/([^/]+)/(.+)$');
    _expectNone('barrels', [
      for (final source in sources)
        if (_featureOf(source.path) case final own?)
          for (final (line, uri) in source.imports)
            if (feature.firstMatch(uri) case final match?
                when match[1] != own && match[2] != '${match[1]}.dart')
              source.at(line),
    ]);
  });

  test('core imports no feature', () {
    _expectNone('core', [
      for (final source in sources)
        if (source.path.startsWith('lib/core/'))
          for (final (line, uri) in source.imports)
            if (uri.startsWith('package:sewlect/features/')) source.at(line),
    ]);
  });

  test('the design system imports no app, API, Riverpod or Dio', () {
    const banned = [
      'package:sewlect/',
      'package:sewlect_api/',
      'package:riverpod',
      'package:flutter_riverpod/',
      'package:hooks_riverpod/',
      'package:dio/',
    ];
    _expectNone('design system', [
      for (final source in sources)
        if (source.path.startsWith('packages/sewlect_ui/lib/'))
          for (final (line, uri) in source.imports)
            if (banned.any(uri.startsWith)) source.at(line),
    ]);
  });

  test('no raw colours or literal text outside the foundations', () {
    final raw = [
      RegExp(r'\bColor\(0x'),
      RegExp(r'\bColors\.(?!transparent\b)'),
      RegExp(r'''\bText\(\s*['"]'''),
    ];
    _expectNone('styling', [
      for (final source in sources)
        if (!source.path.startsWith(_foundations))
          for (final (index, text) in source.lines.indexed)
            if (!_isComment(text) && raw.any((rule) => rule.hasMatch(text)))
              source.at(index + 1),
    ]);
  });

  test('the shared page size is the only one', () {
    final definition = RegExp(r'\bpageSize\s*=');
    _expectNone('page size', [
      for (final source in sources)
        if (source.path != _pagingTuning)
          for (final (index, text) in source.lines.indexed)
            if (!_isComment(text) && definition.hasMatch(text))
              source.at(index + 1),
    ]);
  });
}

const _foundations = 'packages/sewlect_ui/lib/src/foundations/';
const _pagingTuning = 'lib/core/paging/paging_tuning.dart';

/// Exceptions by rule: file path to the reason it may break the rule.
const Map<String, Map<String, String>> _allowed = {};

void _expectNone(String rule, List<String> offences) {
  final allowed = _allowed[rule] ?? const {};
  final left = [
    for (final offence in offences)
      if (!allowed.containsKey(offence.split(':').first)) offence,
  ];
  expect(left, isEmpty, reason: 'Broken "$rule" rule at:\n${left.join('\n')}');
}

bool _isComment(String line) => line.trimLeft().startsWith('//');

String? _featureOf(String path) =>
    RegExp('^lib/features/([^/]+)/').firstMatch(path)?[1];

String? _featureLayer(String path) =>
    RegExp('^lib/features/[^/]+/([^/]+)/').firstMatch(path)?[1];

final class _Source {
  new(this.path, this.lines);

  /// Relative to the app's root, with forward slashes.
  final String path;
  final List<String> lines;

  static final _import = RegExp(r'''^import\s+['"]([^'"]+)['"]''');

  /// Each import's line number and URI.
  Iterable<(int, String)> get imports sync* {
    for (final (index, text) in lines.indexed) {
      if (_import.firstMatch(text) case final match?) {
        yield (index + 1, match[1]!);
      }
    }
  }

  String at(int line) => '$path:$line';
}

List<_Source> _dartFiles(String root) {
  final generated = RegExp(r'(\.g\.dart|\.freezed\.dart)$');
  final localizations = RegExp(r'/app_localizations[^/]*\.dart$');
  return [
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        if (entity.path.replaceAll(r'\', '/') case final path
            when !generated.hasMatch(path) && !localizations.hasMatch(path))
          _Source(path, entity.readAsLinesSync()),
  ];
}
