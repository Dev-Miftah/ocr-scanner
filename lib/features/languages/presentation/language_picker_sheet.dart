import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/languages/data/language_catalog_repository.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/languages/presentation/installed_models_controller.dart';

// Multi-select of installed models. Returns the ordered selection, or null when dismissed.
Future<List<LanguageSelection>?> showLanguagePicker(
  BuildContext context, {
  required List<LanguageSelection> initial,
}) => showModalBottomSheet<List<LanguageSelection>>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _LanguagePickerSheet(initial: initial),
);

class _LanguagePickerSheet extends ConsumerStatefulWidget {
  const new({required this.initial});

  final List<LanguageSelection> initial;

  @override
  ConsumerState<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends ConsumerState<_LanguagePickerSheet> {
  late final List<LanguageSelection> _selected = [...widget.initial];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(languageCatalogProvider).value;
    final installed =
        (ref.watch(installedModelsControllerProvider).value ?? const <InstalledModel>[])
            .where((m) => m.id != 'osd')
            .toList()
          ..sort((a, b) => _name(catalog, a.id).compareTo(_name(catalog, b.id)));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (context, controller) => Column(
        children: [
          ListTile(
            title: Text(l10n.ocrLanguagesTitle, style: Theme.of(context).textTheme.titleLarge),
            subtitle: Text(l10n.ocrLanguagesHint),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              children: [
                for (final model in installed)
                  CheckboxListTile(
                    value: _selected.contains(model.selection),
                    title: Text(_native(catalog, model.id)),
                    subtitle: Text('${_name(catalog, model.id)} · ${model.quality.name}'),
                    secondary: _orderBadge(model.selection),
                    onChanged: (checked) => setState(() {
                      if (checked ?? false) {
                        _selected.add(model.selection);
                      } else if (_selected.length > 1) {
                        _selected.remove(model.selection);
                      }
                    }),
                  ),
                ListTile(
                  leading: const Icon(AppIcons.download),
                  title: Text(l10n.ocrLanguagesGetMore),
                  onTap: () {
                    Navigator.pop(context);
                    unawaited(context.push(AppRoutes.languages));
                  },
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, _selected),
                  child: Text(l10n.actionDone),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _orderBadge(LanguageSelection selection) {
    final index = _selected.indexOf(selection);
    if (index < 0) return null;
    return CircleAvatar(
      radius: 12,
      child: Text('${index + 1}', style: const TextStyle(fontSize: 12)),
    );
  }

  static String _name(LanguageCatalog? catalog, String id) => catalog?.byId(id)?.name ?? id;
  static String _native(LanguageCatalog? catalog, String id) => catalog?.byId(id)?.nativeName ?? id;
}
