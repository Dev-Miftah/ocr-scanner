import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';

typedef DownloadProgress = void Function(int received, int total);

final class DownloadCancelledException implements Exception {
  const new();
}

// Streams a model into "<target>.part", resumes partial files with an HTTP Range request,
// verifies size and git-blob SHA-1, then atomically moves it into place.
class ModelDownloader {
  new({http.Client Function()? clientFactory}) : _clientFactory = clientFactory ?? http.Client.new;

  final http.Client Function() _clientFactory;

  Future<void> download({
    required Uri url,
    required ModelFile expected,
    required File target,
    DownloadProgress? onProgress,
    DownloadCancelSignal? cancel,
  }) async {
    await target.parent.create(recursive: true);
    final part = File('${target.path}.part');
    var offset = part.existsSync() ? part.lengthSync() : 0;
    if (offset > expected.size) {
      await part.delete();
      offset = 0;
    }

    final client = _clientFactory();
    cancel?._onCancel = client.close;
    try {
      if (offset < expected.size) {
        await _fetch(client, url, part, offset, expected.size, onProgress, cancel);
      }
      if (cancel?.isCancelled ?? false) throw const DownloadCancelledException();
      if (part.lengthSync() != expected.size || await _gitBlobSha1(part) != expected.sha1) {
        await part.delete();
        throw const ChecksumFailure();
      }
      await part.rename(target.path);
    } on http.ClientException {
      if (cancel?.isCancelled ?? false) throw const DownloadCancelledException();
      throw const NetworkFailure();
    } on SocketException {
      throw const NetworkFailure();
    } finally {
      client.close();
    }
  }

  Future<void> _fetch(
    http.Client client,
    Uri url,
    File part,
    int offset,
    int total,
    DownloadProgress? onProgress,
    DownloadCancelSignal? cancel,
  ) async {
    final request = http.Request('GET', url);
    if (offset > 0) request.headers['Range'] = 'bytes=$offset-';
    final response = await client.send(request);

    // Server ignored the Range header: start over.
    final append = offset > 0 && response.statusCode == 206;
    if (response.statusCode != 200 && response.statusCode != 206) {
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    var received = append ? offset : 0;
    final sink = part.openWrite(mode: append ? FileMode.append : FileMode.write);
    try {
      await for (final chunk in response.stream) {
        if (cancel?.isCancelled ?? false) throw const DownloadCancelledException();
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
    } finally {
      await sink.flush();
      await sink.close();
    }
  }

  static Future<String> _gitBlobSha1(File file) async {
    final output = _DigestSink();
    final input = sha1.startChunkedConversion(output)
      ..add('blob ${file.lengthSync()}\u0000'.codeUnits);
    await file.openRead().forEach(input.add);
    input.close();
    return output.value.toString();
  }
}

class DownloadCancelSignal {
  bool _cancelled = false;
  void Function()? _onCancel;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _onCancel?.call();
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
