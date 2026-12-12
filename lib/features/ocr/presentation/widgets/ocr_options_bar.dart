import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/languages/presentation/language_picker_sheet.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

// Compact language + layout chooser shown above OCR results; changes re-run recognition.
class OcrOptionsBar extends ConsumerWidget {
  const new({required this.onChanged, super.key});

  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.translate, size: 18),
            label: Text(settings.ocrLanguages.map((l) => l.id).join(' + ')),
            onPressed: () async {
              final picked = await showLanguagePicker(context, initial: settings.ocrLanguages);
              if (picked == null) return;
              await controller.setOcrLanguages(picked);
              onChanged();
            },
          ),
          MenuAnchor(
            builder: (context, menu, _) => ActionChip(
              avatar: const Icon(Icons.view_agenda_outlined, size: 18),
              label: Text(segmentationLabel(l10n, settings.segmentation)),
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            ),
            menuChildren: [
              for (final s in PageSegmentation.values)
                MenuItemButton(
                  leadingIcon: Icon(
                    s == settings.segmentation
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  onPressed: () async {
                    await controller.setSegmentation(s);
                    onChanged();
                  },
                  child: Text(segmentationLabel(l10n, s)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String segmentationLabel(AppLocalizations l10n, PageSegmentation s) => switch (s) {
  PageSegmentation.auto => l10n.psmAuto,
  PageSegmentation.singleColumn => l10n.psmSingleColumn,
  PageSegmentation.singleBlock => l10n.psmSingleBlock,
  PageSegmentation.sparseText => l10n.psmSparse,
  PageSegmentation.singleLine => l10n.psmSingleLine,
};
