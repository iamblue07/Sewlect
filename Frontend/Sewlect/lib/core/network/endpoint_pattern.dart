import 'package:dio/dio.dart';
import 'package:sewlect/core/config/api_contract.dart';

final class EndpointPattern {
  const new(this.method, this.path);

  const new get(String path) : this('GET', path);

  const new post(String path) : this('POST', path);

  static const anyMethod = '*';
  static const _anySegments = '**';

  final String method;
  final String path;

  bool matches(RequestOptions options) =>
      (method == anyMethod || method == options.method.toUpperCase()) &&
      _matchesSegments(_segments(path), _segments(relativePathOf(options)));

  static String relativePathOf(RequestOptions options) {
    final path = options.uri.path;
    return path.startsWith(ApiContract.basePath)
        ? path.substring(ApiContract.basePath.length)
        : path;
  }

  static List<String> _segments(String path) =>
      path.split('/').where((segment) => segment.isNotEmpty).toList();

  static bool _matchesSegments(List<String> pattern, List<String> actual) {
    for (final (index, segment) in pattern.indexed) {
      if (segment == _anySegments) {
        return true;
      }
      if (index >= actual.length || segment != actual[index]) {
        return false;
      }
    }
    return pattern.length == actual.length;
  }
}
