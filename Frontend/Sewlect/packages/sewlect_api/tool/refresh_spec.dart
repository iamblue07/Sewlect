import 'dart:convert';
import 'dart:io';

const _defaultOrigin = 'http://localhost:8080';
const _docsPath = '/v3/api-docs';
const _snapshotPath = 'openapi/sewlect-api.json';

Future<void> main(List<String> arguments) async {
  final origin = Uri.parse(
    arguments.isEmpty ? _defaultOrigin : arguments.first,
  );
  final client = HttpClient();
  try {
    final request = await client.getUrl(origin.replace(path: _docsPath));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != HttpStatus.ok) {
      stderr.writeln('GET $_docsPath returned ${response.statusCode}');
      exitCode = 1;
      return;
    }
    final spec = jsonDecode(body) as Map<String, Object?>;
    final pretty = const JsonEncoder.withIndent('  ').convert(spec);
    final snapshot = File.fromUri(Platform.script.resolve('../$_snapshotPath'));
    await snapshot.parent.create(recursive: true);
    await snapshot.writeAsString('$pretty\n');
    stdout.writeln('Wrote ${snapshot.path}');
  } finally {
    client.close();
  }
}
