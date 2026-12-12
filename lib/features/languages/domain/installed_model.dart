import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';

@immutable
class InstalledModel {
  const new({required this.id, required this.quality, required this.size, this.bundled = false});

  final String id;
  final ModelQuality quality;
  final int size;

  // Shipped inside the app; cannot be deleted.
  final bool bundled;

  // Path relative to the tessdata directory, as Tesseract expects it (without extension).
  String get tesseractId => bundled ? id : '${quality.name}/$id';

  LanguageSelection get selection => LanguageSelection(id, quality);
}
