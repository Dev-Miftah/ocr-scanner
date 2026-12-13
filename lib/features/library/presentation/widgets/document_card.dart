import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/library/presentation/document_labels.dart';
import 'package:ocr_scanner/features/library/presentation/widgets/confidence_badge.dart';

final _whitespace = RegExp(r'\s+');

class DocumentCard extends StatelessWidget {
  const new({
    required this.summary,
    required this.onTap,
    required this.onDelete,
    this.lowThreshold = 60,
    super.key,
  });

  final DocumentSummary summary;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final int lowThreshold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final title = context.documentTitle(summary.title, summary.createdAt);
    final preview = _preview();

    // Swiping isn't available to screen readers, so delete is also offered as a custom action.
    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: context.l10n.actionDelete): onDelete},
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Thumbnail(path: summary.thumbnailPath),
                const SizedBox(width: Insets.md + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: Insets.xs),
                      Text(
                        preview.isEmpty ? context.l10n.ocrNoText : preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: muted,
                          fontStyle: preview.isEmpty ? FontStyle.italic : null,
                        ),
                      ),
                      const SizedBox(height: Insets.sm + 2),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14, color: muted),
                          const SizedBox(width: Insets.xs),
                          Flexible(
                            child: Text(
                              context.relativeDate(summary.updatedAt),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(color: muted),
                            ),
                          ),
                          if (summary.languages.isNotEmpty) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
                              child: Text('·', style: TextStyle(color: muted)),
                            ),
                            Text(
                              context.languagesLabel(summary.languages),
                              style: theme.textTheme.labelMedium?.copyWith(color: muted),
                            ),
                          ],
                          const Spacer(),
                          if (summary.wordCount > 0)
                            ConfidenceBadge(
                              confidence: summary.meanConfidence,
                              lowThreshold: lowThreshold,
                              compact: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // The title is usually the first line, so repeating it in the preview wastes the two lines.
  String _preview() {
    final text = summary.snippet.replaceAll(_whitespace, ' ').trim();
    final title = summary.title;
    if (title.isNotEmpty && text.startsWith(title)) return text.substring(title.length).trim();
    return text;
  }
}

class _Thumbnail extends StatelessWidget {
  const new({required this.path});

  static const _width = 60.0;
  static const _height = 78.0;

  final String path;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(Radii.sm + 2)),
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: SizedBox(
          width: _width,
          height: _height,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            cacheWidth: (_width * dpr).round(),
            errorBuilder: (_, _, _) =>
                Icon(Icons.description_outlined, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class DocumentCardSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(Insets.xs)),
        ),
        child: SizedBox(height: height),
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.all(Radius.circular(Radii.sm + 2)),
              ),
              child: const SizedBox(width: _Thumbnail._width, height: _Thumbnail._height),
            ),
            const SizedBox(width: Insets.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Insets.sm,
                children: [bar(0.6, 16), bar(1, 12), bar(0.8, 12), bar(0.4, 10)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
