import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/languages/presentation/ocr_models_resolver.dart';

void main() {
  late LanguageCatalog catalog;

  setUpAll(() {
    final json =
        jsonDecode(File('assets/languages.json').readAsStringSync()) as Map<String, dynamic>;
    catalog = LanguageCatalog.fromJson(json);
  });

  group('LanguageCatalog (assets/languages.json)', () {
    test('covers every language and script model in all quality tiers', () {
      expect(catalog.models.length, greaterThan(160));
      expect(catalog.models.where((m) => m.isScript).length, 37);
      for (final quality in ModelQuality.values) {
        expect(catalog.sources[quality]!.commit, hasLength(40));
      }
    });

    test('has complete metadata', () {
      for (final model in catalog.models) {
        expect(model.name, isNotEmpty, reason: model.id);
        expect(model.nativeName, isNotEmpty, reason: model.id);
        expect(model.script, isNotEmpty, reason: model.id);
        expect(model.files, isNotEmpty, reason: model.id);
        for (final file in model.files.values) {
          expect(file.sha1, matches(RegExp(r'^[0-9a-f]{40}$')), reason: model.id);
          expect(file.size, greaterThan(0), reason: model.id);
        }
      }
    });

    test('marks right-to-left languages', () {
      for (final id in ['ara', 'heb', 'urd', 'fas', 'script/Arabic']) {
        expect(catalog.byId(id)!.rtl, isTrue, reason: id);
      }
      expect(catalog.byId('ben')!.rtl, isFalse);
    });

    test('builds pinned download URLs', () {
      final url = catalog.downloadUrl(catalog.byId('ben')!, ModelQuality.best);
      expect(
        url.toString(),
        'https://raw.githubusercontent.com/tesseract-ocr/tessdata_best/'
        '${catalog.sources[ModelQuality.best]!.commit}/ben.traineddata',
      );
      final script = catalog.downloadUrl(catalog.byId('script/Bengali')!, ModelQuality.fast);
      expect(script.path, endsWith('/script/Bengali.traineddata'));
    });

    test('suggests languages for an OSD script', () {
      final ids = catalog.suggestionsForScript('Bengali').map((m) => m.id).toList();
      expect(ids, containsAll(['ben', 'asm', 'script/Bengali']));
      expect(ids.last, 'script/Bengali');
      expect(catalog.suggestionsForScript('Katakana').map((m) => m.id), contains('jpn'));
    });

    test('searches by code, English name, native name and script', () {
      final ben = catalog.byId('ben')!;
      expect(ben.matches('বাংলা'), isTrue);
      expect(ben.matches('bengali'), isTrue);
      expect(ben.matches('BEN'), isTrue);
      expect(ben.matches('arabic'), isFalse);
    });
  });

  group('LanguageSelection', () {
    test('round-trips through its string form', () {
      const s = LanguageSelection('script/Bengali', ModelQuality.best);
      expect(LanguageSelection.parse(s.encode()), s);
      expect(LanguageSelection.parse('eng'), const LanguageSelection('eng', ModelQuality.fast));
    });
  });

  group('resolveTesseractModels', () {
    const installed = [
      InstalledModel(id: 'eng', quality: ModelQuality.fast, size: 1, bundled: true),
      InstalledModel(id: 'ben', quality: ModelQuality.best, size: 1),
      InstalledModel(id: 'script/Arabic', quality: ModelQuality.fast, size: 1),
    ];

    test('maps selections to tessdata-relative ids', () {
      final ids = resolveTesseractModels(const [
        LanguageSelection('ben', ModelQuality.best),
        LanguageSelection('eng', ModelQuality.best),
        LanguageSelection('script/Arabic', ModelQuality.fast),
      ], installed);
      expect(ids, ['best/ben', 'eng', 'fast/script/Arabic']);
    });

    test('reports every missing model', () {
      expect(
        () => resolveTesseractModels(const [
          LanguageSelection('ben', ModelQuality.fast),
          LanguageSelection('hin', ModelQuality.fast),
        ], installed),
        throwsA(isA<ModelMissingFailure>().having((f) => f.models, 'models', hasLength(2))),
      );
    });
  });
}
