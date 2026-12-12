import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'language_catalog_repository.g.dart';

@Riverpod(keepAlive: true)
Future<LanguageCatalog> languageCatalog(Ref ref) async {
  final raw = await rootBundle.loadString('assets/languages.json');
  return LanguageCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
