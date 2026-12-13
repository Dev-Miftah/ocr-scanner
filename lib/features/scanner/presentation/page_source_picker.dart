import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';

enum PageSource { camera, images, pdf }

// The camera plugin has no desktop implementation; desktops import files instead.
bool get isCameraSupported => Platform.isAndroid || Platform.isIOS;

Future<PageSource?> showPageSourceSheet(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<PageSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCameraSupported)
            ListTile(
              leading: const Icon(AppIcons.scan),
              title: Text(l10n.addFromCamera),
              onTap: () => Navigator.pop(context, PageSource.camera),
            ),
          ListTile(
            leading: const Icon(AppIcons.images),
            title: Text(l10n.addFromImages),
            onTap: () => Navigator.pop(context, PageSource.images),
          ),
          ListTile(
            leading: const Icon(AppIcons.pdf),
            title: Text(l10n.addFromPdf),
            onTap: () => Navigator.pop(context, PageSource.pdf),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Future<List<String>> pickPageFiles(PageSource source) async {
  final picked = switch (source) {
    PageSource.camera => const <PlatformFile>[],
    PageSource.images => await FilePicker.pickFiles(type: FileType.image),
    PageSource.pdf => await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    ),
  };
  return [for (final file in picked) ?file.path];
}
