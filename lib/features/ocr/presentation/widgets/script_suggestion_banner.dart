import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/features/languages/data/language_catalog_repository.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

// After OSD, suggests languages for the detected script that the current selection doesn't cover.
class ScriptSuggestionBanner extends ConsumerWidget {
  const new({required this.osd, super.key});

  static const _minScriptConfidence = 1.0;

  final OsdResult? osd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final osd = this.osd;
    final catalog = ref.watch(languageCatalogProvider).value;
    final selected = ref.watch(settingsControllerProvider.select((s) => s.ocrLanguages));
    if (osd == null || catalog == null || osd.scriptConfidence < _minScriptConfidence) {
      return const SizedBox.shrink();
    }
    final selectedScripts = {for (final s in selected) catalog.byId(s.id)?.script};
    final suggestions = catalog.suggestionsForScript(osd.script);
    if (suggestions.isEmpty || selectedScripts.contains(suggestions.first.script)) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final names = suggestions.where((m) => !m.isScript).take(3).map((m) => m.nativeName).join(', ');
    return MaterialBanner(
      leading: const Icon(AppIcons.magic),
      content: Text(l10n.ocrScriptDetected(osd.script, names.isEmpty ? osd.script : names)),
      actions: [
        TextButton(
          onPressed: () => context.push(AppRoutes.languages),
          child: Text(l10n.actionGetLanguages),
        ),
      ],
    );
  }
}
