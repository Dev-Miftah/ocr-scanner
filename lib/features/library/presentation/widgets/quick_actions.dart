import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/scanner/presentation/page_source_picker.dart';

class QuickActions extends StatelessWidget {
  const new({required this.onSelected, this.showCamera, super.key});

  final ValueChanged<PageSource> onSelected;

  // Defaults to the platform check; overridable so tests can cover both layouts.
  final bool? showCamera;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Insets.md,
        children: [
          if (showCamera ?? isCameraSupported)
            Expanded(
              child: _ActionCard(
                icon: AppIcons.scan,
                label: l10n.actionScan,
                caption: l10n.quickActionScanHint,
                emphasized: true,
                onTap: () => onSelected(PageSource.camera),
              ),
            ),
          Expanded(
            child: _ActionCard(
              icon: AppIcons.images,
              label: l10n.quickActionImages,
              caption: l10n.quickActionImagesHint,
              onTap: () => onSelected(PageSource.images),
            ),
          ),
          Expanded(
            child: _ActionCard(
              icon: AppIcons.pdf,
              label: l10n.quickActionPdf,
              caption: l10n.quickActionPdfHint,
              onTap: () => onSelected(PageSource.pdf),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = emphasized ? scheme.onPrimary : scheme.onSurface;
    final muted = emphasized ? scheme.onPrimary.withValues(alpha: 0.8) : scheme.onSurfaceVariant;
    return Card(
      color: emphasized ? scheme.primary : null,
      shape: emphasized ? const RoundedRectangleBorder(borderRadius: Radii.card) : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Insets.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: emphasized
                      ? scheme.onPrimary.withValues(alpha: 0.16)
                      : scheme.primaryContainer,
                  borderRadius: Radii.control,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Insets.sm + 2),
                  child: Icon(
                    icon,
                    size: 22,
                    color: emphasized ? scheme.onPrimary : scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: Insets.md),
              Text(label, style: theme.textTheme.titleSmall?.copyWith(color: foreground)),
              const SizedBox(height: 2),
              Text(
                caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
