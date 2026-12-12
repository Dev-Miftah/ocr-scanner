import 'package:material_ui/material_ui.dart';

enum ModelQuality {
  fast,
  standard,
  best;

  static ModelQuality parse(String? value) => values.asNameMap()[value] ?? fast;
}

enum ModelKind { language, script, special }

@immutable
class ModelFile {
  const new({required this.path, required this.size, required this.sha1});

  factory fromJson(Map<String, dynamic> json) => ModelFile(
    path: json['path'] as String,
    size: json['size'] as int,
    sha1: json['sha1'] as String,
  );

  final String path;
  final int size;

  // Git blob SHA-1: sha1("blob <size>\0" + bytes).
  final String sha1;
}

@immutable
class LanguageModel {
  const new({
    required this.id,
    required this.kind,
    required this.name,
    required this.nativeName,
    required this.script,
    required this.files,
    this.rtl = false,
    this.historical = false,
  });

  factory fromJson(Map<String, dynamic> json) => LanguageModel(
    id: json['id'] as String,
    kind: ModelKind.values.byName(json['kind'] as String),
    name: json['name'] as String,
    nativeName: json['native'] as String,
    script: json['script'] as String,
    rtl: json['rtl'] as bool? ?? false,
    historical: json['historical'] as bool? ?? false,
    files: {
      for (final MapEntry(:key, :value) in (json['files'] as Map<String, dynamic>).entries)
        ModelQuality.parse(key): ModelFile.fromJson(value as Map<String, dynamic>),
    },
  );

  final String id;
  final ModelKind kind;
  final String name;
  final String nativeName;
  final String script;
  final bool rtl;
  final bool historical;
  final Map<ModelQuality, ModelFile> files;

  bool get isScript => kind == ModelKind.script;
  bool get isSelectable => kind != ModelKind.special || id == 'equ';

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return id.toLowerCase().contains(q) ||
        name.toLowerCase().contains(q) ||
        nativeName.toLowerCase().contains(q) ||
        script.toLowerCase().contains(q);
  }
}

@immutable
class ModelSource {
  const new({required this.repo, required this.commit});

  final String repo;
  final String commit;
}

@immutable
class LanguageCatalog {
  const new({required this.sources, required this.models});

  factory fromJson(Map<String, dynamic> json) {
    final version = json['schemaVersion'] as int;
    if (version != 1) throw FormatException('Unsupported languages.json schema $version');
    return LanguageCatalog(
      sources: {
        for (final MapEntry(:key, :value) in (json['sources'] as Map<String, dynamic>).entries)
          ModelQuality.parse(key): ModelSource(
            repo: (value as Map<String, dynamic>)['repo'] as String,
            commit: value['commit'] as String,
          ),
      },
      models: [
        for (final m in json['models'] as List<dynamic>)
          LanguageModel.fromJson(m as Map<String, dynamic>),
      ],
    );
  }

  final Map<ModelQuality, ModelSource> sources;
  final List<LanguageModel> models;

  LanguageModel? byId(String id) {
    for (final model in models) {
      if (model.id == id) return model;
    }
    return null;
  }

  Uri downloadUrl(LanguageModel model, ModelQuality quality) {
    final source = sources[quality]!;
    final file = model.files[quality]!;
    return Uri.parse(
      'https://raw.githubusercontent.com/${source.repo}/${source.commit}/${file.path}',
    );
  }

  // Languages written in an OSD-detected script, most specific first; the script model last.
  List<LanguageModel> suggestionsForScript(String script) {
    final normalized = switch (script) {
      'Katakana' || 'Hiragana' => 'Japanese',
      _ => script,
    };
    return [
      ...models.where(
        (m) => m.kind == ModelKind.language && !m.historical && m.script == normalized,
      ),
      ...models.where((m) => m.isScript && m.script == normalized),
    ];
  }
}

// A language chosen for OCR together with the model quality to load.
@immutable
class LanguageSelection {
  const new(this.id, this.quality);

  factory parse(String value) {
    final parts = value.split(':');
    return LanguageSelection(parts.first, ModelQuality.parse(parts.length > 1 ? parts[1] : null));
  }

  final String id;
  final ModelQuality quality;

  String encode() => '$id:${quality.name}';

  @override
  bool operator ==(Object other) =>
      other is LanguageSelection && other.id == id && other.quality == quality;

  @override
  int get hashCode => Object.hash(id, quality);

  @override
  String toString() => encode();
}
