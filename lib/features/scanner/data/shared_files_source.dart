import 'dart:io';

import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shared_files_source.g.dart';

// Images and PDFs shared to the app from other apps (Android share sheet / "Open with").
@Riverpod(keepAlive: true)
Stream<List<String>> sharedFiles(Ref ref) async* {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  final plugin = ReceiveSharingIntent.instance;

  final initial = _usable(await plugin.getInitialMedia());
  if (initial.isNotEmpty) {
    yield initial;
    await plugin.reset();
  }
  yield* plugin.getMediaStream().map(_usable).where((paths) => paths.isNotEmpty);
}

List<String> _usable(List<SharedMediaFile> files) => [
  for (final file in files)
    if (_isSupported(file)) file.path,
];

bool _isSupported(SharedMediaFile file) {
  if (file.type == SharedMediaType.image) return true;
  if (file.type != SharedMediaType.file) return false;
  final mime = file.mimeType ?? '';
  return mime == 'application/pdf' || mime.startsWith('image/');
}
