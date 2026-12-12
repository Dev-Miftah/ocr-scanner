import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:http/http.dart' as http;
import 'package:yaml/yaml.dart';

const _repos = {'fast': 'tessdata_fast', 'standard': 'tessdata', 'best': 'tessdata_best'};
const _suffix = '.traineddata';

// Usage: dart run bin/gen_languages.dart [--ref main] [--out ../../assets/languages.json]
// Set GITHUB_TOKEN to avoid the anonymous API rate limit.
Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('ref', defaultsTo: 'main', help: 'Branch, tag or commit for all three repos')
    ..addOption('out', defaultsTo: '../../assets/languages.json')
    ..addOption('metadata', defaultsTo: 'metadata.yaml');
  final options = parser.parse(args);
  final client = _GitHub(Platform.environment['GITHUB_TOKEN']);

  final metadata = loadYaml(File(options['metadata'] as String).readAsStringSync()) as YamlMap;
  final languages = metadata['languages'] as YamlMap;
  final scripts = metadata['scripts'] as YamlMap;

  final sources = <String, Map<String, String>>{};
  final files = <String, Map<String, Map<String, Object>>>{};
  for (final MapEntry(key: quality, value: repo) in _repos.entries) {
    final commit = await client.resolveCommit(repo, options['ref'] as String);
    sources[quality] = {'repo': 'tesseract-ocr/$repo', 'commit': commit};
    for (final entry in await client.tree(repo, commit)) {
      final path = entry['path'] as String;
      if (entry['type'] != 'blob' || !path.endsWith(_suffix)) continue;
      final id = path.substring(0, path.length - _suffix.length);
      (files[id] ??= {})[quality] = {
        'path': path,
        'size': entry['size'] as int,
        'sha1': entry['sha'] as String,
      };
    }
    stderr.writeln(
      '$repo@${commit.substring(0, 7)}: ${files.values.where((f) => f.containsKey(quality)).length} models',
    );
  }

  final models = <Map<String, Object?>>[];
  final missingMetadata = <String>[];
  for (final id in files.keys.toList()..sort()) {
    final isScript = id.startsWith('script/');
    final key = isScript ? id.substring('script/'.length) : id;
    final meta = (isScript ? scripts[key] : languages[key]) as YamlMap?;
    if (meta == null) {
      missingMetadata.add(id);
      continue;
    }
    models.add({
      'id': id,
      'kind': isScript ? 'script' : (meta['group'] == 'special' ? 'special' : 'language'),
      'name': meta['name'],
      'native': meta['native'],
      'script': meta['script'],
      if (meta['rtl'] == true) 'rtl': true,
      if (meta['group'] == 'historical') 'historical': true,
      'files': files[id],
    });
  }
  if (missingMetadata.isNotEmpty) {
    stderr.writeln('Add metadata.yaml entries for: ${missingMetadata.join(', ')}');
    exitCode = 1;
    return;
  }

  final output = {'schemaVersion': 1, 'sources': sources, 'models': models};
  File(options['out'] as String)
      .writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(output)}\n');
  stderr.writeln('Wrote ${models.length} models to ${options['out']}');
  client.close();
}

class _GitHub {
  new(this._token);

  final String? _token;
  final _http = http.Client();

  Map<String, String> get _headers => {
    'Accept': 'application/vnd.github+json',
    'User-Agent': 'ocr-scanner-gen-languages',
    if (_token != null && _token.isNotEmpty) 'Authorization': 'Bearer $_token',
  };

  Future<String> resolveCommit(String repo, String ref) async {
    final json = (await _get('repos/tesseract-ocr/$repo/commits/$ref'))! as Map<String, dynamic>;
    return json['sha'] as String;
  }

  Future<List<Map<String, dynamic>>> tree(String repo, String commit) async {
    final json =
        (await _get('repos/tesseract-ocr/$repo/git/trees/$commit?recursive=1'))!
            as Map<String, dynamic>;
    if (json['truncated'] == true) throw StateError('Tree for $repo is truncated');
    return (json['tree'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<Object?> _get(String path) async {
    final response = await _http.get(Uri.parse('https://api.github.com/$path'), headers: _headers);
    if (response.statusCode != 200) {
      throw HttpException('GET $path failed: ${response.statusCode} ${response.body}');
    }
    return jsonDecode(response.body);
  }

  void close() => _http.close();
}
