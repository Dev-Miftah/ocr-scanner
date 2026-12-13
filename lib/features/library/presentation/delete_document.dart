import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/library/data/document_repository.dart';

// Deletes at once and offers Undo; files go only when the snackbar closes without it.
// Returns false when nothing was deleted, so callers can restore any optimistic UI.
Future<bool> deleteDocumentWithUndo(
  BuildContext context,
  WidgetRef ref,
  String documentId, {
  VoidCallback? onUndone,
}) async {
  final repository = ref.read(documentRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;

  final DeletedDocument? deleted;
  try {
    deleted = await repository.delete(documentId);
  } on Object catch (e, stack) {
    reportError(e, stack, context: 'while deleting document $documentId');
    if (context.mounted) context.showFailure(e);
    return false;
  }
  if (deleted == null) return false;

  messenger.hideCurrentSnackBar();
  final snackBar = messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.documentDeleted),
      persist: false,
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => unawaited(
          repository
              .restore(deleted!)
              .then((_) => onUndone?.call())
              .catchError(
                (Object e, StackTrace stack) =>
                    reportError(e, stack, context: 'while restoring document $documentId'),
              ),
        ),
      ),
    ),
  );
  unawaited(
    snackBar.closed.then((reason) async {
      // Undo restores asynchronously; purging now could race it and delete restored files.
      if (reason == SnackBarClosedReason.action) return;
      await repository.purgeFiles(documentId);
    }),
  );
  return true;
}
