import 'package:ocr_kit/src/models/ocr_result.dart';

// Columns: level page block par line word left top width height conf text
abstract final class TesseractTsvParser {
  static const _wordLevel = '5';

  static List<OcrWord> parseWords(String tsv) {
    final words = <OcrWord>[];
    for (final row in tsv.split('\n')) {
      final c = row.split('\t');
      if (c.length < 12 || c[0] != _wordLevel) continue;
      final text = c.sublist(11).join('\t').trim();
      final confidence = double.tryParse(c[10]) ?? -1;
      if (text.isEmpty || confidence < 0) continue;
      words.add(
        OcrWord(
          text: text,
          box: OcrBox(int.parse(c[6]), int.parse(c[7]), int.parse(c[8]), int.parse(c[9])),
          confidence: confidence,
          block: int.parse(c[2]),
          paragraph: int.parse(c[3]),
          line: int.parse(c[4]),
        ),
      );
    }
    return words;
  }
}
