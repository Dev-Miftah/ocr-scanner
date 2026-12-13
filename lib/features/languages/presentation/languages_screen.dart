import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/utils/format.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/features/languages/data/language_catalog_repository.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/languages/presentation/download_controller.dart';
import 'package:ocr_scanner/features/languages/presentation/installed_models_controller.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

enum _Filter { all, installed, scripts, historical }

class LanguagesScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends ConsumerState<LanguagesScreen> {
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(languageCatalogProvider);
    final installed =
        ref.watch(installedModelsControllerProvider).value ?? const <InstalledModel>[];
    final quality = ref.watch(settingsControllerProvider.select((s) => s.downloadQuality));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.languagesTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              hintText: l10n.languagesSearchHint,
              leading: const Icon(AppIcons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
        ),
      ),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => FailureView(failure: AppFailure.from(e)),
        data: (catalog) {
          final models = _visible(catalog, installed, quality);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _QualityPicker(quality: quality)),
              SliverToBoxAdapter(child: _filterChips(l10n)),
              if (models.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l10n.languagesNoMatch)),
                )
              else
                SliverList.builder(
                  itemCount: models.length,
                  itemBuilder: (_, i) =>
                      LanguageTile(model: models[i], quality: quality, installed: installed),
                ),
            ],
          );
        },
      ),
    );
  }

  List<LanguageModel> _visible(
    LanguageCatalog catalog,
    List<InstalledModel> installed,
    ModelQuality quality,
  ) {
    final ids = {for (final m in installed) m.id};
    final result =
        catalog.models.where((m) {
          if (m.kind == ModelKind.special && m.id != 'equ') return false;
          if (!m.matches(_query)) return false;
          return switch (_filter) {
            _Filter.all => !m.historical,
            _Filter.installed => ids.contains(m.id),
            _Filter.scripts => m.isScript,
            _Filter.historical => m.historical,
          };
        }).toList()..sort((a, b) {
          final ai = ids.contains(a.id) ? 0 : 1;
          final bi = ids.contains(b.id) ? 0 : 1;
          if (ai != bi) return ai.compareTo(bi);
          if (a.isScript != b.isScript) return a.isScript ? 1 : -1;
          return a.name.compareTo(b.name);
        });
    return result;
  }

  Widget _filterChips(AppLocalizations l10n) {
    final labels = {
      _Filter.all: l10n.languagesFilterAll,
      _Filter.installed: l10n.languagesFilterInstalled,
      _Filter.scripts: l10n.languagesFilterScripts,
      _Filter.historical: l10n.languagesFilterHistorical,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final MapEntry(:key, :value) in labels.entries)
            ChoiceChip(
              label: Text(value),
              selected: _filter == key,
              onSelected: (_) => setState(() => _filter = key),
            ),
        ],
      ),
    );
  }
}

class _QualityPicker extends ConsumerWidget {
  const new({required this.quality});

  final ModelQuality quality;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ModelQuality>(
            segments: [
              ButtonSegment(value: ModelQuality.fast, label: Text(l10n.qualityFast)),
              ButtonSegment(value: ModelQuality.standard, label: Text(l10n.qualityStandard)),
              ButtonSegment(value: ModelQuality.best, label: Text(l10n.qualityBest)),
            ],
            selected: {quality},
            onSelectionChanged: (s) =>
                ref.read(settingsControllerProvider.notifier).setDownloadQuality(s.first),
          ),
          const SizedBox(height: 8),
          Text(switch (quality) {
            ModelQuality.fast => l10n.qualityFastHint,
            ModelQuality.standard => l10n.qualityStandardHint,
            ModelQuality.best => l10n.qualityBestHint,
          }, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class LanguageTile extends ConsumerWidget {
  const new({required this.model, required this.quality, required this.installed, super.key});

  static const int _confirmAbove = 30 * 1024 * 1024;

  final LanguageModel model;
  final ModelQuality quality;
  final List<InstalledModel> installed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = LanguageSelection(model.id, quality);
    final task = ref.watch(downloadControllerProvider.select((m) => m[key]));
    final file = model.files[quality];
    final installedHere = installed.find(model.id, quality);
    final installedQualities = [
      for (final m in installed)
        if (m.id == model.id)
          if (m.bundled) l10n.languagesBundled else _qualityLabel(l10n, m.quality),
    ];

    final subtitle = [
      model.name,
      model.script,
      if (installedQualities.isNotEmpty) l10n.languagesInstalledAs(installedQualities.join(', ')),
    ].join(' · ');

    return ListTile(
      title: Text(
        model.nativeName,
        textDirection: model.rtl ? TextDirection.rtl : null,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: switch ((task, installedHere, file)) {
        (DownloadTask(status: DownloadStatus.downloading), _, _) => _DownloadingIndicator(
          task: task!,
          onCancel: () => ref.read(downloadControllerProvider.notifier).cancel(key),
        ),
        (DownloadTask(status: DownloadStatus.failed, :final failure), _, _) => IconButton(
          tooltip: failure?.message(l10n),
          icon: Icon(AppIcons.retry, color: Theme.of(context).colorScheme.error),
          onPressed: () => ref.read(downloadControllerProvider.notifier).start(model, quality),
        ),
        (_, final InstalledModel m, _) when !m.bundled => IconButton(
          tooltip: l10n.actionDelete,
          icon: const Icon(AppIcons.delete),
          onPressed: () => _confirmDelete(context, ref, m),
        ),
        (_, InstalledModel(), _) => const Icon(AppIcons.installed),
        (_, null, null) => Text(l10n.languagesUnavailable),
        (_, null, final ModelFile f) => TextButton.icon(
          icon: const Icon(AppIcons.download),
          label: Text(formatBytes(f.size)),
          onPressed: () => _download(context, ref, f),
        ),
      },
    );
  }

  Future<void> _download(BuildContext context, WidgetRef ref, ModelFile file) async {
    final l10n = context.l10n;
    if (file.size > _confirmAbove) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(model.name),
          content: Text(l10n.languagesLargeDownload(formatBytes(file.size))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.actionCancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.actionDownload)),
          ],
        ),
      );
      if (ok != true) return;
    }
    await ref.read(downloadControllerProvider.notifier).start(model, quality);
    final failure = ref
        .read(downloadControllerProvider)[LanguageSelection(model.id, quality)]
        ?.failure;
    if (failure != null && context.mounted) context.showFailure(failure);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, InstalledModel m) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.languagesDeleteTitle(model.name)),
        content: Text(l10n.languagesDeleteBody(formatBytes(m.size))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.actionDelete)),
        ],
      ),
    );
    if (ok ?? false) await ref.read(installedModelsControllerProvider.notifier).delete(m);
  }

  static String _qualityLabel(AppLocalizations l10n, ModelQuality q) => switch (q) {
    ModelQuality.fast => l10n.qualityFast,
    ModelQuality.standard => l10n.qualityStandard,
    ModelQuality.best => l10n.qualityBest,
  };
}

class _DownloadingIndicator extends StatelessWidget {
  const new({required this.task, required this.onCancel});

  final DownloadTask task;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(value: task.fraction == 0 ? null : task.fraction),
          IconButton(
            tooltip: context.l10n.actionCancel,
            iconSize: 18,
            icon: const Icon(AppIcons.close),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
