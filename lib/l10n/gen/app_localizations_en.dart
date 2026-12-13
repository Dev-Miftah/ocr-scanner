// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OCR Scanner';

  @override
  String get libraryEmptyTitle => 'Scan your first document';

  @override
  String get libraryEmptyBody => 'Recognised text is saved here, on this device only.';

  @override
  String get actionScan => 'Scan';

  @override
  String get actionSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDynamicColor => 'Dynamic colour';

  @override
  String get settingsDynamicColorSubtitle => 'Use colours from your wallpaper (Android 12+)';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get appLanguageSystem => 'System default';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutDescription =>
      'An offline, open-source document scanner with on-device OCR in more than 100 languages. Nothing leaves your device.';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCopy => 'Copy text';

  @override
  String get actionImportImage => 'Import image';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get ocrRecognizing => 'Recognising text…';

  @override
  String get ocrResultTitle => 'Recognised text';

  @override
  String ocrProgress(int percent) {
    return '$percent% done';
  }

  @override
  String get ocrTabText => 'Text';

  @override
  String get ocrTabImage => 'Image';

  @override
  String get ocrShowBoxes => 'Show word boxes';

  @override
  String get ocrLowConfidenceHint => 'Words in red were recognised with low confidence';

  @override
  String get ocrNoText => 'No text was found on this page.';

  @override
  String ocrStats(int words, int confidence, String seconds) {
    return '$words words · $confidence% confidence · $seconds s';
  }

  @override
  String ocrWordInfo(String word, int confidence) {
    return '“$word” · $confidence% confidence';
  }

  @override
  String errorModelMissing(String models) {
    return 'The language model is missing: $models. Download it in the language manager.';
  }

  @override
  String get errorCancelled => 'Cancelled.';

  @override
  String get errorUnsupportedFormat => 'This file format can\'t be opened on this device.';

  @override
  String get errorDiskFull => 'Not enough storage space. Free some space and try again.';

  @override
  String get errorNetwork => 'Network error. Check your connection and try again.';

  @override
  String get errorChecksum => 'The download was corrupted and has been deleted. Please try again.';

  @override
  String get errorCameraPermission => 'Camera access is needed to scan documents.';

  @override
  String errorUnexpected(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionDownload => 'Download';

  @override
  String get actionDone => 'Done';

  @override
  String get actionLanguages => 'OCR languages';

  @override
  String get languagesTitle => 'OCR languages';

  @override
  String get languagesSearchHint => 'Search 160+ languages and scripts';

  @override
  String get languagesNoMatch => 'No language matches your search.';

  @override
  String get languagesFilterAll => 'All';

  @override
  String get languagesFilterInstalled => 'Installed';

  @override
  String get languagesFilterScripts => 'Scripts';

  @override
  String get languagesFilterHistorical => 'Historical';

  @override
  String get qualityFast => 'Fast';

  @override
  String get qualityStandard => 'Standard';

  @override
  String get qualityBest => 'Best';

  @override
  String get qualityFastHint => 'Small and quick. Good for clear printed text.';

  @override
  String get qualityStandardHint => 'Larger models that also include the legacy engine.';

  @override
  String get qualityBestHint => 'Most accurate and slowest. Best for difficult scans.';

  @override
  String get languagesBundled => 'built in';

  @override
  String languagesInstalledAs(String qualities) {
    return 'installed: $qualities';
  }

  @override
  String get languagesUnavailable => 'Not available';

  @override
  String languagesLargeDownload(String size) {
    return 'This model is $size. Download it now?';
  }

  @override
  String languagesDeleteTitle(String language) {
    return 'Delete $language?';
  }

  @override
  String languagesDeleteBody(String size) {
    return 'This frees $size. You can download it again later.';
  }

  @override
  String get ocrLanguagesTitle => 'Recognition languages';

  @override
  String get ocrLanguagesHint =>
      'Pick every language on the page. The first one is the main language.';

  @override
  String get ocrLanguagesGetMore => 'Download more languages';

  @override
  String get actionGetLanguages => 'Get languages';

  @override
  String get psmAuto => 'Automatic layout';

  @override
  String get psmSingleColumn => 'Single column';

  @override
  String get psmSingleBlock => 'Single block';

  @override
  String get psmSparse => 'Sparse text';

  @override
  String get psmSingleLine => 'Single line';

  @override
  String ocrScriptDetected(String script, String languages) {
    return '$script script detected. For better results, add $languages.';
  }

  @override
  String get actionNewScan => 'New scan';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get addFromCamera => 'Scan with camera';

  @override
  String get addFromImages => 'Import images';

  @override
  String get addFromPdf => 'Import PDF';

  @override
  String editorTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'No pages',
    );
    return '$_temp0';
  }

  @override
  String editorPageLabel(int number) {
    return 'Page $number';
  }

  @override
  String get editorCrop => 'Crop';

  @override
  String get editorRotate => 'Rotate';

  @override
  String get editorFilter => 'Filter';

  @override
  String get editorAddPage => 'Add page';

  @override
  String get editorRecognize => 'Recognise text';

  @override
  String get editorProcessing => 'Processing…';

  @override
  String get editorEmptyTitle => 'No pages yet';

  @override
  String get editorEmptyBody => 'Scan or import pages to get started.';

  @override
  String get editorDiscardTitle => 'Discard this scan?';

  @override
  String get editorDiscardBody => 'The pages have not been saved and will be lost.';

  @override
  String get editorDeletePageTitle => 'Delete this page?';

  @override
  String get filterOriginal => 'Original';

  @override
  String get filterGrayscale => 'Grayscale';

  @override
  String get filterBlackWhite => 'Black & white';

  @override
  String get filterEnhanced => 'Enhanced';

  @override
  String get filterApplyToAll => 'Apply to all pages';

  @override
  String get cropTitle => 'Adjust corners';

  @override
  String get cropDetect => 'Detect edges';

  @override
  String get cropWholeImage => 'Whole image';

  @override
  String get cropNoEdges => 'No document edges found';

  @override
  String get cameraFlashOff => 'Flash off';

  @override
  String get cameraFlashAuto => 'Flash auto';

  @override
  String get cameraFlashOn => 'Flash on';

  @override
  String get cameraTorch => 'Torch';

  @override
  String get cameraAutoCapture => 'Auto-capture';

  @override
  String get cameraCapture => 'Take photo';

  @override
  String get cameraLooking => 'Looking for a document…';

  @override
  String get cameraHoldSteady => 'Hold steady…';

  @override
  String get cameraUnavailable => 'No camera is available on this device.';

  @override
  String get librarySubtitle => 'Scan, recognise and keep text offline.';

  @override
  String get librarySearchHint => 'Search your documents';

  @override
  String get libraryRecent => 'Recent';

  @override
  String librarySearchEmpty(String query) {
    return 'No documents match “$query”.';
  }

  @override
  String get libraryLoadFailed => 'Your documents couldn\'t be loaded.';

  @override
  String get quickActionScanHint => 'Use the camera';

  @override
  String get quickActionImages => 'Images';

  @override
  String get quickActionImagesHint => 'From your gallery';

  @override
  String get quickActionPdf => 'PDF';

  @override
  String get quickActionPdfHint => 'From your files';

  @override
  String dateToday(String time) {
    return 'Today, $time';
  }

  @override
  String dateYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String documentUntitled(String date) {
    return 'Scan · $date';
  }

  @override
  String get documentRename => 'Rename';

  @override
  String get documentTitleLabel => 'Title';

  @override
  String get documentDeleted => 'Document deleted';

  @override
  String get documentNotFound => 'This document no longer exists.';

  @override
  String documentConfidence(int percent) {
    return '$percent% confidence';
  }

  @override
  String documentWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String documentRecognizingAgain(int percent) {
    return 'Recognising again… $percent%';
  }

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionSave => 'Save';

  @override
  String get ocrOnDevice => 'Everything happens on this device. Nothing is uploaded.';

  @override
  String get documentRecognizeAgain => 'Recognise again';

  @override
  String get documentRecognizeAgainHint =>
      'Pick the languages and layout, then run recognition again. This replaces your edits to the text.';

  @override
  String get filterByDate => 'Filter by date';

  @override
  String get dateAnyTime => 'Any time';

  @override
  String get dateFilterToday => 'Today';

  @override
  String get dateLast7Days => 'Last 7 days';

  @override
  String get dateLast30Days => 'Last 30 days';

  @override
  String get dateThisYear => 'This year';

  @override
  String get dateCustomRange => 'Custom range…';

  @override
  String libraryResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get libraryFilterEmpty => 'No documents match these filters.';
}
