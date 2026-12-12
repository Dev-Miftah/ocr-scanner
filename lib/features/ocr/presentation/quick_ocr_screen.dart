import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/ocr/presentation/quick_ocr_controller.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/ocr_options_bar.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/ocr_text_editor.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/script_suggestion_banner.dart';
import 'package:ocr_scanner/features/ocr/presentation/widgets/word_box_overlay.dart';

class QuickOcrScreen extends ConsumerWidget {
  const new({required this.imagePath, super.key});

  final String imagePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quickOcrControllerProvider(imagePath);
    final state = ref.watch(provider);
    final l10n = context.l10n;

    return switch (state) {
      QuickOcrRunning(:final progress) => Scaffold(
        appBar: AppBar(title: Text(l10n.ocrRecognizing)),
        body: _Progress(progress: progress, onCancel: ref.read(provider.notifier).cancel),
      ),
      QuickOcrFailed(:final failure) => Scaffold(
        appBar: AppBar(title: Text(l10n.ocrResultTitle)),
        body: FailureView(
          failure: failure,
          onRetry: ref.read(provider.notifier).retry,
          actions: [
            if (failure is ModelMissingFailure)
              FilledButton(
                onPressed: () => context.push(AppRoutes.languages),
                child: Text(l10n.actionGetLanguages),
              ),
          ],
        ),
      ),
      QuickOcrDone(:final imageBytes, :final result, :final osd) => _ResultView(
        imageBytes: imageBytes,
        result: result,
        osd: osd,
        onOptionsChanged: ref.read(provider.notifier).retry,
      ),
    };
  }
}

class _Progress extends StatelessWidget {
  const new({required this.progress, required this.onCancel});

  final int progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(value: progress == 0 ? null : progress / 100),
            const SizedBox(height: 16),
            Text(l10n.ocrProgress(progress)),
            const SizedBox(height: 24),
            TextButton(onPressed: onCancel, child: Text(l10n.actionCancel)),
          ],
        ),
      ),
    );
  }
}

class _ResultView extends StatefulWidget {
  const new({
    required this.imageBytes,
    required this.result,
    required this.osd,
    required this.onOptionsChanged,
  });

  final Uint8List imageBytes;
  final OcrPageResult result;
  final OsdResult? osd;
  final VoidCallback onOptionsChanged;

  @override
  State<_ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<_ResultView> {
  late String _text = widget.result.text;
  bool _showBoxes = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = widget.result;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.ocrResultTitle),
          actions: [
            IconButton(
              tooltip: l10n.actionCopy,
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _text));
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.copiedToClipboard)));
                }
              },
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.ocrTabText),
              Tab(text: l10n.ocrTabImage),
            ],
          ),
        ),
        body: Column(
          children: [
            ScriptSuggestionBanner(osd: widget.osd),
            OcrOptionsBar(onChanged: widget.onOptionsChanged),
            Expanded(
              child: TabBarView(
                children: [
                  Column(
                    children: [
                      ListTile(
                        dense: true,
                        title: Text(
                          l10n.ocrStats(
                            result.words.length,
                            result.meanConfidence.round(),
                            (result.elapsed.inMilliseconds / 1000).toStringAsFixed(1),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: result.isEmpty
                            ? Center(child: Text(l10n.ocrNoText))
                            : OcrTextEditor(initialText: result.text, onChanged: (t) => _text = t),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      SwitchListTile(
                        dense: true,
                        title: Text(l10n.ocrShowBoxes),
                        subtitle: Text(l10n.ocrLowConfidenceHint),
                        value: _showBoxes,
                        onChanged: (v) => setState(() => _showBoxes = v),
                      ),
                      Expanded(
                        child: InteractiveViewer(
                          maxScale: 6,
                          child: Center(
                            child: WordBoxOverlay(
                              image: MemoryImage(widget.imageBytes),
                              result: result,
                              showBoxes: _showBoxes,
                              onWordTap: (w) => ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.ocrWordInfo(w.text, w.confidence.round())),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
