import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/languages/domain/installed_model.dart';
import 'package:ocr_scanner/features/languages/domain/language_model.dart';
import 'package:ocr_scanner/features/languages/presentation/installed_models_controller.dart';

// Maps the user's language choice to Tesseract model ids, failing with every missing model at once.
List<String> resolveTesseractModels(
  List<LanguageSelection> selections,
  List<InstalledModel> installed,
) {
  final ids = <String>[];
  final missing = <String>[];
  for (final selection in selections) {
    final model = installed.find(selection.id, selection.quality);
    if (model == null) {
      missing.add('${selection.id} (${selection.quality.name})');
    } else {
      ids.add(model.tesseractId);
    }
  }
  if (missing.isNotEmpty) throw ModelMissingFailure(missing);
  return ids;
}
