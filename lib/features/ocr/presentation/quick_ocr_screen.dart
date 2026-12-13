import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/ocr/presentation/quick_ocr_controller.dart';

// Progress and failure only: a successful run is saved and replaced by its document page.
class QuickOcrScreen extends ConsumerWidget {
  const new({required this.imagePath, super.key});

  final String imagePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quickOcrControllerProvider(imagePath);
    final l10n = context.l10n;
    ref.listen(provider, (_, next) {
      if (next is QuickOcrSaved) {
        context.pushReplacement(AppRoutes.documentPath(next.documentId), extra: next.osd);
      }
    });

    return switch (ref.watch(provider)) {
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
      final state => Scaffold(
        appBar: AppBar(),
        body: _Progress(
          progress: state is QuickOcrRunning ? state.progress : 100,
          onCancel: ref.read(provider.notifier).cancel,
        ),
      ),
    };
  }
}

class _Progress extends StatelessWidget {
  const new({required this.progress, required this.onCancel});

  static const _size = 128.0;

  final int progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Insets.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: _size,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress == 0 ? null : progress / 100,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                  Center(
                    child: Text(
                      l10n.ocrProgress(progress),
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Insets.xl),
            Text(l10n.ocrRecognizing, style: theme.textTheme.titleLarge),
            const SizedBox(height: Insets.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Insets.xs + 2,
              children: [
                Icon(AppIcons.lock, size: 16, color: muted),
                Flexible(
                  child: Text(
                    l10n.ocrOnDevice,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.xxl),
            OutlinedButton(onPressed: onCancel, child: Text(l10n.actionCancel)),
          ],
        ),
      ),
    );
  }
}
