import 'package:flutter/foundation.dart';
import 'package:ocr_kit/ocr_kit.dart';

@immutable
class DocumentSummary {
  const new({
    required this.id,
    required this.title,
    required this.snippet,
    required this.thumbnailPath,
    required this.createdAt,
    required this.updatedAt,
    required this.languages,
    required this.meanConfidence,
    required this.wordCount,
  });

  final String id;

  // Empty when the text had no usable first line; the UI shows a dated fallback instead.
  final String title;
  final String snippet;
  final String thumbnailPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> languages;
  final double meanConfidence;
  final int wordCount;
}

@immutable
class RecognisedPage {
  const new({
    required this.id,
    required this.position,
    required this.imagePath,
    required this.thumbnailPath,
    required this.text,
    required this.result,
  });

  final String id;
  final int position;
  final String imagePath;
  final String thumbnailPath;

  // The user's edited text; [result] keeps the original recognition and its word boxes.
  final String text;
  final OcrPageResult result;

  List<String> get languages => languagesOf(result.models);

  RecognisedPage copyWith({
    String? imagePath,
    String? thumbnailPath,
    String? text,
    OcrPageResult? result,
  }) => RecognisedPage(
    id: id,
    position: position,
    imagePath: imagePath ?? this.imagePath,
    thumbnailPath: thumbnailPath ?? this.thumbnailPath,
    text: text ?? this.text,
    result: result ?? this.result,
  );
}

@immutable
class RecognisedDocument {
  const new({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.pages,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RecognisedPage> pages;

  RecognisedPage get firstPage => pages.first;

  RecognisedDocument copyWith({String? title, DateTime? updatedAt, List<RecognisedPage>? pages}) =>
      RecognisedDocument(
        id: id,
        title: title ?? this.title,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        pages: pages ?? this.pages,
      );
}

// Model ids carry a quality tier ("best/ben"); people only care about the language code.
List<String> languagesOf(List<String> models) => [
  for (final m in models)
    if (m != 'osd') m.split('/').last,
];

const _maxTitleLength = 60;
final _letter = RegExp(r'\p{L}', unicode: true);
final _whitespace = RegExp(r'\s+');

// The first line with at least three letters, so stray marks and numbers don't become titles.
String titleFromText(String text) {
  for (final raw in text.split('\n')) {
    final line = raw.trim().replaceAll(_whitespace, ' ');
    if (_letter.allMatches(line).length < 3) continue;
    if (line.length <= _maxTitleLength) return line;
    final cut = line.substring(0, _maxTitleLength);
    final space = cut.lastIndexOf(' ');
    return '${(space > _maxTitleLength ~/ 2 ? cut.substring(0, space) : cut).trimRight()}…';
  }
  return '';
}
