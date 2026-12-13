import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/library/presentation/delete_document.dart';
import 'package:ocr_scanner/features/library/presentation/document_controller.dart';
import 'package:ocr_scanner/features/library/presentation/document_labels.dart';
import 'package:ocr_scanner/features/library/presentation/widgets/confidence_badge.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/ocr_options_bar.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/ocr_text_editor.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/script_suggestion_banner.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/word_box_overlay.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

enum _View { text, image }

enum _MenuAction { rename, delete }

class DocumentScreen extends ConsumerStatefulWidget {
  const new({required this.documentId, this.initialOsd, super.key});

  final String documentId;

  // Script detection from the recognition that created the document, for the suggestion banner.
  final OsdResult? initialOsd;

  @override
  ConsumerState<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends ConsumerState<DocumentScreen> {
  _View _view = _View.text;
  bool _showBoxes = true;

  DocumentControllerProvider get _provider => documentControllerProvider(widget.documentId);

  @override
  Widget build(BuildContext context) {
    return switch (ref.watch(_provider)) {
      AsyncValue(:final value?) => _content(value),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(),
        body: FailureView(failure: AppFailure.from(error)),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }

  Widget _content(DocumentViewState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final document = state.document;
    final page = state.page;
    final lowThreshold = ref.watch(
      settingsControllerProvider.select((s) => s.lowConfidenceThreshold),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.documentTitle(document.title, document.createdAt),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: l10n.documentRecognizeAgain,
            icon: const Icon(AppIcons.retry),
            onPressed: state.isRecognizing ? null : _recognizeAgain,
          ),
          PopupMenuButton<_MenuAction>(
            icon: const Icon(AppIcons.more),
            onSelected: (action) => switch (action) {
              _MenuAction.rename => _rename(document.title),
              _MenuAction.delete => _delete(),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuAction.rename,
                child: ListTile(
                  leading: const Icon(AppIcons.edit),
                  title: Text(l10n.documentRename),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.delete,
                child: ListTile(
                  leading: Icon(AppIcons.delete, color: theme.colorScheme.error),
                  title: Text(l10n.actionDelete),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: _view == _View.text && page.text.trim().isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _copy(page.text),
              icon: const Icon(AppIcons.copy),
              label: Text(l10n.actionCopy),
            )
          : null,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScriptSuggestionBanner(osd: state.osd ?? widget.initialOsd),
            if (state.progress case final progress?)
              _RecognizingStrip(
                progress: progress,
                onCancel: ref.read(_provider.notifier).cancelRecognition,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xs, Insets.lg, Insets.md),
              child: Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (page.result.words.isNotEmpty)
                    ConfidenceBadge(
                      confidence: page.result.meanConfidence,
                      lowThreshold: lowThreshold,
                    ),
                  _MetaChip(
                    icon: AppIcons.words,
                    label: l10n.documentWords(page.result.words.length),
                  ),
                  if (page.languages.isNotEmpty)
                    _MetaChip(
                      icon: AppIcons.languages,
                      label: context.languagesLabel(page.languages),
                    ),
                  _MetaChip(icon: AppIcons.time, label: context.relativeDate(document.updatedAt)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
              child: SegmentedButton<_View>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _View.text,
                    icon: const Icon(AppIcons.text),
                    label: Text(l10n.ocrTabText),
                  ),
                  ButtonSegment(
                    value: _View.image,
                    icon: const Icon(AppIcons.image),
                    label: Text(l10n.ocrTabImage),
                  ),
                ],
                selected: {_view},
                onSelectionChanged: (s) => setState(() => _view = s.first),
              ),
            ),
            const SizedBox(height: Insets.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.lg),
                child: switch (_view) {
                  _View.text => _TextPanel(
                    text: page.text,
                    readOnly: state.isRecognizing,
                    onChanged: ref.read(_provider.notifier).updateText,
                  ),
                  _View.image => _ImagePanel(
                    imagePath: page.imagePath,
                    result: page.result,
                    lowThreshold: lowThreshold,
                    showBoxes: _showBoxes,
                    onShowBoxesChanged: (v) => setState(() => _showBoxes = v),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.copiedToClipboard)));
  }

  Future<void> _recognizeAgain() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RecognizeAgainSheet(),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(_provider.notifier).recognizeAgain();
    } on Object catch (e) {
      if (mounted) context.showFailure(e);
    }
  }

  Future<void> _rename(String current) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: current),
    );
    if (title == null || !mounted) return;
    try {
      await ref.read(_provider.notifier).rename(title);
    } on Object catch (e) {
      if (mounted) context.showFailure(e);
    }
  }

  Future<void> _delete() async {
    await ref.read(_provider.notifier).saveNow();
    if (!mounted) return;
    // The helper captures the messenger synchronously, so its snackbar outlives this screen.
    final deletion = deleteDocumentWithUndo(context, ref, widget.documentId);
    context.pop();
    await deletion;
  }
}

class _MetaChip extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(Radii.sm)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs + 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Insets.xs + 2,
          children: [
            Icon(icon, size: 14, color: color),
            Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _RecognizingStrip extends StatelessWidget {
  const new({required this.progress, required this.onCancel});

  final int progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.sm, Insets.sm),
      child: Row(
        spacing: Insets.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Insets.xs + 2,
              children: [
                Text(
                  l10n.documentRecognizingAgain(progress),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                LinearProgressIndicator(value: progress == 0 ? null : progress / 100),
              ],
            ),
          ),
          TextButton(onPressed: onCancel, child: Text(l10n.actionCancel)),
        ],
      ),
    );
  }
}

class _TextPanel extends StatelessWidget {
  const new({required this.text, required this.readOnly, required this.onChanged});

  final String text;
  final bool readOnly;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Theme(
        // The editor sits on the card; the global filled input style would draw a second box.
        data: theme.copyWith(inputDecorationTheme: const InputDecorationThemeData()),
        child: Stack(
          children: [
            OcrTextEditor(initialText: text, readOnly: readOnly, onChanged: onChanged),
            if (text.isEmpty)
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(Insets.lg),
                  child: Text(
                    context.l10n.ocrNoText,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ImagePanel extends StatelessWidget {
  const new({
    required this.imagePath,
    required this.result,
    required this.lowThreshold,
    required this.showBoxes,
    required this.onShowBoxesChanged,
  });

  final String imagePath;
  final OcrPageResult result;
  final int lowThreshold;
  final bool showBoxes;
  final ValueChanged<bool> onShowBoxesChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Insets.sm,
      children: [
        Expanded(
          child: Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: Center(
                      child: WordBoxOverlay(
                        image: FileImage(File(imagePath)),
                        result: result,
                        showBoxes: showBoxes,
                        lowConfidenceThreshold: lowThreshold.toDouble(),
                        onWordTap: (w) => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(l10n.ocrWordInfo(w.text, w.confidence.round()))),
                          ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: Insets.sm,
                  right: Insets.sm,
                  child: FilterChip(
                    label: Text(l10n.ocrShowBoxes),
                    selected: showBoxes,
                    onSelected: onShowBoxesChanged,
                    backgroundColor: theme.colorScheme.surface,
                  ),
                ),
              ],
            ),
          ),
        ),
        Text(
          l10n.ocrLowConfidenceHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RecognizeAgainSheet extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.documentRecognizeAgain, style: theme.textTheme.titleLarge),
            const SizedBox(height: Insets.sm),
            Text(
              l10n.documentRecognizeAgainHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Insets.lg),
            // The bar edits the default options; the run reads them once the sheet closes.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OcrOptionsBar(onChanged: () {}),
            ),
            const SizedBox(height: Insets.xl),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(AppIcons.retry),
              label: Text(l10n.documentRecognizeAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const new({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.documentRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.documentTitleLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
