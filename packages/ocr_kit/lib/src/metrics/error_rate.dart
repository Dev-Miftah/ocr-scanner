import 'dart:math' as math;

import 'package:characters/characters.dart';
import 'package:meta/meta.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

@immutable
final class ErrorRates {
  const new({
    required this.charErrors,
    required this.charTotal,
    required this.wordErrors,
    required this.wordTotal,
  });

  // CER and WER per the usual definition: edit distance / reference length.
  // Characters are grapheme clusters, so a Bengali conjunct counts as one unit.
  factory compute(String reference, String hypothesis) {
    final ref = normalize(reference);
    final hyp = normalize(hypothesis);
    final refChars = ref.characters.toList();
    final hypChars = hyp.characters.toList();
    final refWords = ref.isEmpty ? <String>[] : ref.split(' ');
    final hypWords = hyp.isEmpty ? <String>[] : hyp.split(' ');
    return ErrorRates(
      charErrors: levenshtein(refChars, hypChars),
      charTotal: refChars.length,
      wordErrors: levenshtein(refWords, hypWords),
      wordTotal: refWords.length,
    );
  }

  final int charErrors;
  final int charTotal;
  final int wordErrors;
  final int wordTotal;

  double get cer => charTotal == 0 ? 0 : charErrors / charTotal;
  double get wer => wordTotal == 0 ? 0 : wordErrors / wordTotal;

  ErrorRates operator +(ErrorRates other) => ErrorRates(
    charErrors: charErrors + other.charErrors,
    charTotal: charTotal + other.charTotal,
    wordErrors: wordErrors + other.wordErrors,
    wordTotal: wordTotal + other.wordTotal,
  );

  static const zero = ErrorRates(charErrors: 0, charTotal: 0, wordErrors: 0, wordTotal: 0);

  // NFC, all whitespace runs collapsed to one space, trimmed.
  static String normalize(String text) => unorm.nfc(text).replaceAll(RegExp(r'\s+'), ' ').trim();

  static int levenshtein<T>(List<T> a, List<T> b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var previous = List<int>.generate(b.length + 1, (i) => i);
    var current = List<int>.filled(b.length + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        current[j] = math.min(
          math.min(current[j - 1] + 1, previous[j] + 1),
          previous[j - 1] + cost,
        );
      }
      final swap = previous;
      previous = current;
      current = swap;
    }
    return previous[b.length];
  }
}
