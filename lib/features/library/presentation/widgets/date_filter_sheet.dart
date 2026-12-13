import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/library/domain/history_filter.dart';
import 'package:ocr_scanner/features/library/presentation/document_labels.dart';

Future<DateFilter?> showDateFilterSheet(BuildContext context, DateFilter current) =>
    showModalBottomSheet<DateFilter>(
      context: context,
      builder: (_) => _DateFilterSheet(current: current),
    );

class _DateFilterSheet extends StatelessWidget {
  const new({required this.current});

  final DateFilter current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isCustom = current.preset == DatePreset.custom;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.filterByDate, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Insets.lg),
            Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final preset in DateFilter.presets)
                  ChoiceChip(
                    label: Text(context.dateFilterLabel(preset)),
                    selected: current == preset,
                    onSelected: (_) => Navigator.pop(context, preset),
                  ),
                ChoiceChip(
                  avatar: const Icon(AppIcons.calendar, size: 18),
                  label: Text(isCustom ? context.dateFilterLabel(current) : l10n.dateCustomRange),
                  selected: isCustom,
                  onSelected: (_) => _pickRange(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDateRange: current.preset == DatePreset.custom
          ? DateTimeRange(start: current.firstDay!, end: current.lastDay!)
          : null,
    );
    if (range != null && context.mounted) {
      Navigator.pop(context, DateFilter.custom(range.start, range.end));
    }
  }
}
