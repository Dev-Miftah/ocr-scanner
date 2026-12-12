import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/empty_state.dart';
import 'package:ocr_scanner/features/scanner/presentation/page_source_picker.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

class LibraryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        onPressed: () => _newScan(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.actionNewScan),
      ),
    );
  }

  Future<void> _newScan(BuildContext context, WidgetRef ref) async {
    final source = await showPageSourceSheet(context);
    if (source == null || !context.mounted) return;
    final session = ref.read(scanSessionControllerProvider.notifier);
    if (source == PageSource.camera) {
      await session.clear();
      if (context.mounted) await context.push(AppRoutes.scan);
      return;
    }
    final paths = await pickPageFiles(source);
    if (paths.isEmpty || !context.mounted) return;
    await session.clear();
    unawaited(session.importFiles(paths));
    if (context.mounted) await context.push(AppRoutes.editor);
  }
}
