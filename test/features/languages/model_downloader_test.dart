import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/languages/data/model_downloader.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';

String _gitBlobSha1(List<int> bytes) =>
    sha1.convert([...'blob ${bytes.length}\u0000'.codeUnits, ...bytes]).toString();

void main() {
  late Directory dir;
  final payload = List<int>.generate(50000, (i) => i % 251);
  final expected = ModelFile(
    path: 'x.traineddata',
    size: payload.length,
    sha1: _gitBlobSha1(payload),
  );
  final url = Uri.parse('https://example.org/x.traineddata');

  setUp(() => dir = Directory.systemTemp.createTempSync('downloader_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  ModelDownloader downloader(Future<http.StreamedResponse> Function(http.BaseRequest) handler) =>
      ModelDownloader(clientFactory: () => MockClient.streaming((r, _) => handler(r)));

  http.StreamedResponse respond(List<int> body, {int status = 200}) =>
      http.StreamedResponse(Stream.value(body), status, contentLength: body.length);

  test('downloads, verifies and moves the model into place', () async {
    final target = File('${dir.path}/fast/x.traineddata');
    final progress = <int>[];
    await downloader((_) async => respond(payload)).download(
      url: url,
      expected: expected,
      target: target,
      onProgress: (received, _) => progress.add(received),
    );
    expect(target.readAsBytesSync(), payload);
    expect(File('${target.path}.part').existsSync(), isFalse);
    expect(progress.last, payload.length);
  });

  test('rejects a corrupted download and removes the partial file', () async {
    final target = File('${dir.path}/x.traineddata');
    final corrupted = [...payload]..[100] = 0;
    await expectLater(
      downloader((_) async => respond(corrupted))
          .download(url: url, expected: expected, target: target),
      throwsA(isA<ChecksumFailure>()),
    );
    expect(target.existsSync(), isFalse);
    expect(File('${target.path}.part').existsSync(), isFalse);
  });

  test('resumes a partial download with a Range request', () async {
    final target = File('${dir.path}/x.traineddata');
    File('${target.path}.part').writeAsBytesSync(payload.sublist(0, 20000));
    String? range;
    await downloader((request) async {
      range = request.headers['Range'];
      return respond(payload.sublist(20000), status: 206);
    }).download(url: url, expected: expected, target: target);
    expect(range, 'bytes=20000-');
    expect(target.readAsBytesSync(), payload);
  });

  test('starts over when the server ignores Range', () async {
    final target = File('${dir.path}/x.traineddata');
    File('${target.path}.part').writeAsBytesSync(payload.sublist(0, 20000));
    await downloader((_) async => respond(payload))
        .download(url: url, expected: expected, target: target);
    expect(target.readAsBytesSync(), payload);
  });

  test('can be cancelled', () async {
    final target = File('${dir.path}/x.traineddata');
    final signal = DownloadCancelSignal()..cancel();
    await expectLater(
      downloader((_) async => respond(payload))
          .download(url: url, expected: expected, target: target, cancel: signal),
      throwsA(isA<DownloadCancelledException>()),
    );
    expect(target.existsSync(), isFalse);
  });

  test('maps HTTP errors', () async {
    await expectLater(
      downloader((_) async => respond([], status: 404))
          .download(url: url, expected: expected, target: File('${dir.path}/x.traineddata')),
      throwsA(isA<HttpException>()),
    );
  });
}
