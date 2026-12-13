import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/editor/presentation/widgets/page_preview.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';

// Thumbnails of every page: tap to jump, long-press and drag to reorder.
class PageStrip extends StatelessWidget {
  const new({
    required this.pages,
    required this.selectedIndex,
    required this.onSelect,
    required this.onReorder,
    required this.onAdd,
    this.busy = false,
    super.key,
  });

  final List<ScanPage> pages;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final ReorderCallback onReorder;
  final VoidCallback onAdd;
  final bool busy;

  static const _height = 96.0;
  static const _thumbWidth = 68.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: _height,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        buildDefaultDragHandles: false,
        itemCount: pages.length,
        onReorderItem: onReorder,
        itemBuilder: (context, index) {
          final page = pages[index];
          final selected = index == selectedIndex;
          return ReorderableDelayedDragStartListener(
            key: ValueKey(page.id),
            index: index,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                selected: selected,
                button: true,
                label: l10n.editorPageLabel(index + 1),
                child: InkWell(
                  onTap: () => onSelect(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: _thumbWidth,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? scheme.primary : scheme.outlineVariant,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PagePreview(page: page, maxDimension: 240, fit: BoxFit.cover),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            color: scheme.surface.withValues(alpha: 0.8),
                            child: Text(
                              '${index + 1}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        footer: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: SizedBox(
            width: _thumbWidth,
            child: busy
                ? const Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : OutlinedButton(
                    onPressed: onAdd,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Icon(AppIcons.add, semanticLabel: l10n.editorAddPage),
                  ),
          ),
        ),
      ),
    );
  }
}
