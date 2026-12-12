import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/empty_state.dart';

class LibraryScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.libraryTitle),
        actions: [
          IconButton(
            tooltip: l10n.actionLanguages,
            icon: const Icon(Icons.translate),
            onPressed: () => context.push(AppRoutes.languages),
          ),
          IconButton(
            tooltip: l10n.actionSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: EmptyState(
        icon: Icons.document_scanner_outlined,
        title: l10n.libraryEmptyTitle,
        message: l10n.libraryEmptyBody,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _importImage(context),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(l10n.actionImportImage),
      ),
    );
  }

  Future<void> _importImage(BuildContext context) async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    final path = picked.firstOrNull?.path;
    if (path != null && context.mounted) {
      await context.push(AppRoutes.quickOcr, extra: path);
    }
  }
}
