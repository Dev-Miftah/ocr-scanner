import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/editor/presentation/widgets/page_preview.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

String filterLabel(AppLocalizations l10n, ImageFilter filter) => switch (filter) {
  ImageFilter.original => l10n.filterOriginal,
  ImageFilter.grayscale => l10n.filterGrayscale,
  ImageFilter.blackWhite => l10n.filterBlackWhite,
  ImageFilter.enhanced => l10n.filterEnhanced,
};

Future<void> showFilterSheet(BuildContext context, ScanPage page) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => _FilterSheet(pageId: page.id),
);

class _FilterSheet extends ConsumerStatefulWidget {
  const new({required this.pageId});

  final String pageId;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  var _applyToAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final page = ref.watch(
      scanSessionControllerProvider.select(
        (s) => s.pages.where((p) => p.id == widget.pageId).firstOrNull,
      ),
    );
    if (page == null) return const SizedBox.shrink();
    final controller = ref.read(scanSessionControllerProvider.notifier);

    void select(ImageFilter filter) {
      if (_applyToAll) {
        controller.setFilterForAll(filter);
      } else {
        controller.setFilter(page.id, filter);
      }
    }

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 150,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final filter in ImageFilter.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: InkWell(
                      onTap: () => select(filter),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        children: [
                          Container(
                            width: 84,
                            height: 112,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: page.filter == filter
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                width: page.filter == filter ? 2.5 : 1,
                              ),
                            ),
                            child: PagePreview(
                              page: page.copyWith(filter: filter),
                              maxDimension: 300,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            filterLabel(l10n, filter),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SwitchListTile(
            title: Text(l10n.filterApplyToAll),
            value: _applyToAll,
            onChanged: (value) {
              setState(() => _applyToAll = value);
              if (value) controller.setFilterForAll(page.filter);
            },
          ),
        ],
      ),
    );
  }
}
