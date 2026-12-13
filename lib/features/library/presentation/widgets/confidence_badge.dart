import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_palette.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';

enum ConfidenceLevel {
  high,
  medium,
  low;

  static const _high = 85;

  static ConfidenceLevel of(double confidence, {int lowThreshold = 60}) => confidence >= _high
      ? high
      : confidence >= lowThreshold
      ? medium
      : low;
}

class ConfidenceBadge extends StatelessWidget {
  const new({required this.confidence, this.compact = false, this.lowThreshold = 60, super.key});

  final double confidence;
  final bool compact;
  final int lowThreshold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    final percent = confidence.round();
    final (background, foreground, dot) = switch (ConfidenceLevel.of(
      confidence,
      lowThreshold: lowThreshold,
    )) {
      ConfidenceLevel.high => (
        palette.successContainer,
        palette.onSuccessContainer,
        palette.success,
      ),
      ConfidenceLevel.medium => (
        palette.warningContainer,
        palette.onWarningContainer,
        palette.warning,
      ),
      ConfidenceLevel.low => (scheme.errorContainer, scheme.onErrorContainer, scheme.error),
    };
    final label = context.l10n.documentConfidence(percent);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(Radii.sm)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? Insets.sm : Insets.md,
            vertical: compact ? 2 : Insets.xs + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Insets.xs + 2,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 6),
              ),
              Text(
                compact ? '$percent%' : label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
