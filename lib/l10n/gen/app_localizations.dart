import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('bn'), Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'OCR Scanner'**
  String get appTitle;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan your first document'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Recognised text is saved here, on this device only.'**
  String get libraryEmptyBody;

  /// No description provided for @actionScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get actionScan;

  /// No description provided for @actionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get actionSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsDynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic colour'**
  String get settingsDynamicColor;

  /// No description provided for @settingsDynamicColorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use colours from your wallpaper (Android 12+)'**
  String get settingsDynamicColorSubtitle;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsAppLanguage;

  /// No description provided for @appLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appLanguageSystem;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'An offline, open-source document scanner with on-device OCR in more than 100 languages. Nothing leaves your device.'**
  String get aboutDescription;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get aboutSourceCode;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get actionCopy;

  /// No description provided for @actionImportImage.
  ///
  /// In en, this message translates to:
  /// **'Import image'**
  String get actionImportImage;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @ocrRecognizing.
  ///
  /// In en, this message translates to:
  /// **'Recognising text…'**
  String get ocrRecognizing;

  /// No description provided for @ocrResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognised text'**
  String get ocrResultTitle;

  /// No description provided for @ocrProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String ocrProgress(int percent);

  /// No description provided for @ocrTabText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get ocrTabText;

  /// No description provided for @ocrTabImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get ocrTabImage;

  /// No description provided for @ocrShowBoxes.
  ///
  /// In en, this message translates to:
  /// **'Show word boxes'**
  String get ocrShowBoxes;

  /// No description provided for @ocrLowConfidenceHint.
  ///
  /// In en, this message translates to:
  /// **'Words in red were recognised with low confidence'**
  String get ocrLowConfidenceHint;

  /// No description provided for @ocrNoText.
  ///
  /// In en, this message translates to:
  /// **'No text was found on this page.'**
  String get ocrNoText;

  /// No description provided for @ocrStats.
  ///
  /// In en, this message translates to:
  /// **'{words} words · {confidence}% confidence · {seconds} s'**
  String ocrStats(int words, int confidence, String seconds);

  /// No description provided for @ocrWordInfo.
  ///
  /// In en, this message translates to:
  /// **'“{word}” · {confidence}% confidence'**
  String ocrWordInfo(String word, int confidence);

  /// No description provided for @errorModelMissing.
  ///
  /// In en, this message translates to:
  /// **'The language model is missing: {models}. Download it in the language manager.'**
  String errorModelMissing(String models);

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'This file format can\'t be opened on this device.'**
  String get errorUnsupportedFormat;

  /// No description provided for @errorDiskFull.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space. Free some space and try again.'**
  String get errorDiskFull;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorChecksum.
  ///
  /// In en, this message translates to:
  /// **'The download was corrupted and has been deleted. Please try again.'**
  String get errorChecksum;

  /// No description provided for @errorCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera access is needed to scan documents.'**
  String get errorCameraPermission;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String errorUnexpected(String error);

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get actionDownload;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionLanguages.
  ///
  /// In en, this message translates to:
  /// **'OCR languages'**
  String get actionLanguages;

  /// No description provided for @languagesTitle.
  ///
  /// In en, this message translates to:
  /// **'OCR languages'**
  String get languagesTitle;

  /// No description provided for @languagesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search 160+ languages and scripts'**
  String get languagesSearchHint;

  /// No description provided for @languagesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No language matches your search.'**
  String get languagesNoMatch;

  /// No description provided for @languagesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get languagesFilterAll;

  /// No description provided for @languagesFilterInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get languagesFilterInstalled;

  /// No description provided for @languagesFilterScripts.
  ///
  /// In en, this message translates to:
  /// **'Scripts'**
  String get languagesFilterScripts;

  /// No description provided for @languagesFilterHistorical.
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get languagesFilterHistorical;

  /// No description provided for @qualityFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get qualityFast;

  /// No description provided for @qualityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get qualityStandard;

  /// No description provided for @qualityBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get qualityBest;

  /// No description provided for @qualityFastHint.
  ///
  /// In en, this message translates to:
  /// **'Small and quick. Good for clear printed text.'**
  String get qualityFastHint;

  /// No description provided for @qualityStandardHint.
  ///
  /// In en, this message translates to:
  /// **'Larger models that also include the legacy engine.'**
  String get qualityStandardHint;

  /// No description provided for @qualityBestHint.
  ///
  /// In en, this message translates to:
  /// **'Most accurate and slowest. Best for difficult scans.'**
  String get qualityBestHint;

  /// No description provided for @languagesBundled.
  ///
  /// In en, this message translates to:
  /// **'built in'**
  String get languagesBundled;

  /// No description provided for @languagesInstalledAs.
  ///
  /// In en, this message translates to:
  /// **'installed: {qualities}'**
  String languagesInstalledAs(String qualities);

  /// No description provided for @languagesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get languagesUnavailable;

  /// No description provided for @languagesLargeDownload.
  ///
  /// In en, this message translates to:
  /// **'This model is {size}. Download it now?'**
  String languagesLargeDownload(String size);

  /// No description provided for @languagesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {language}?'**
  String languagesDeleteTitle(String language);

  /// No description provided for @languagesDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This frees {size}. You can download it again later.'**
  String languagesDeleteBody(String size);

  /// No description provided for @ocrLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognition languages'**
  String get ocrLanguagesTitle;

  /// No description provided for @ocrLanguagesHint.
  ///
  /// In en, this message translates to:
  /// **'Pick every language on the page. The first one is the main language.'**
  String get ocrLanguagesHint;

  /// No description provided for @ocrLanguagesGetMore.
  ///
  /// In en, this message translates to:
  /// **'Download more languages'**
  String get ocrLanguagesGetMore;

  /// No description provided for @actionGetLanguages.
  ///
  /// In en, this message translates to:
  /// **'Get languages'**
  String get actionGetLanguages;

  /// No description provided for @psmAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic layout'**
  String get psmAuto;

  /// No description provided for @psmSingleColumn.
  ///
  /// In en, this message translates to:
  /// **'Single column'**
  String get psmSingleColumn;

  /// No description provided for @psmSingleBlock.
  ///
  /// In en, this message translates to:
  /// **'Single block'**
  String get psmSingleBlock;

  /// No description provided for @psmSparse.
  ///
  /// In en, this message translates to:
  /// **'Sparse text'**
  String get psmSparse;

  /// No description provided for @psmSingleLine.
  ///
  /// In en, this message translates to:
  /// **'Single line'**
  String get psmSingleLine;

  /// No description provided for @ocrScriptDetected.
  ///
  /// In en, this message translates to:
  /// **'{script} script detected. For better results, add {languages}.'**
  String ocrScriptDetected(String script, String languages);

  /// No description provided for @actionNewScan.
  ///
  /// In en, this message translates to:
  /// **'New scan'**
  String get actionNewScan;

  /// No description provided for @actionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// No description provided for @addFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get addFromCamera;

  /// No description provided for @addFromImages.
  ///
  /// In en, this message translates to:
  /// **'Import images'**
  String get addFromImages;

  /// No description provided for @addFromPdf.
  ///
  /// In en, this message translates to:
  /// **'Import PDF'**
  String get addFromPdf;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages} =1{1 page} other{{count} pages}}'**
  String editorTitle(int count);

  /// No description provided for @editorPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String editorPageLabel(int number);

  /// No description provided for @editorCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get editorCrop;

  /// No description provided for @editorRotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get editorRotate;

  /// No description provided for @editorFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get editorFilter;

  /// No description provided for @editorAddPage.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get editorAddPage;

  /// No description provided for @editorRecognize.
  ///
  /// In en, this message translates to:
  /// **'Recognise text'**
  String get editorRecognize;

  /// No description provided for @editorProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get editorProcessing;

  /// No description provided for @editorEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pages yet'**
  String get editorEmptyTitle;

  /// No description provided for @editorEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan or import pages to get started.'**
  String get editorEmptyBody;

  /// No description provided for @editorDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this scan?'**
  String get editorDiscardTitle;

  /// No description provided for @editorDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The pages have not been saved and will be lost.'**
  String get editorDiscardBody;

  /// No description provided for @editorDeletePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this page?'**
  String get editorDeletePageTitle;

  /// No description provided for @filterOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get filterOriginal;

  /// No description provided for @filterGrayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale'**
  String get filterGrayscale;

  /// No description provided for @filterBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'Black & white'**
  String get filterBlackWhite;

  /// No description provided for @filterEnhanced.
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get filterEnhanced;

  /// No description provided for @filterApplyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to all pages'**
  String get filterApplyToAll;

  /// No description provided for @cropTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust corners'**
  String get cropTitle;

  /// No description provided for @cropDetect.
  ///
  /// In en, this message translates to:
  /// **'Detect edges'**
  String get cropDetect;

  /// No description provided for @cropWholeImage.
  ///
  /// In en, this message translates to:
  /// **'Whole image'**
  String get cropWholeImage;

  /// No description provided for @cropNoEdges.
  ///
  /// In en, this message translates to:
  /// **'No document edges found'**
  String get cropNoEdges;

  /// No description provided for @cameraFlashOff.
  ///
  /// In en, this message translates to:
  /// **'Flash off'**
  String get cameraFlashOff;

  /// No description provided for @cameraFlashAuto.
  ///
  /// In en, this message translates to:
  /// **'Flash auto'**
  String get cameraFlashAuto;

  /// No description provided for @cameraFlashOn.
  ///
  /// In en, this message translates to:
  /// **'Flash on'**
  String get cameraFlashOn;

  /// No description provided for @cameraTorch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get cameraTorch;

  /// No description provided for @cameraAutoCapture.
  ///
  /// In en, this message translates to:
  /// **'Auto-capture'**
  String get cameraAutoCapture;

  /// No description provided for @cameraCapture.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get cameraCapture;

  /// No description provided for @cameraLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for a document…'**
  String get cameraLooking;

  /// No description provided for @cameraHoldSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold steady…'**
  String get cameraHoldSteady;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get cameraUnavailable;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan, recognise and keep text offline.'**
  String get librarySubtitle;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your documents'**
  String get librarySearchHint;

  /// No description provided for @libraryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get libraryRecent;

  /// No description provided for @librarySearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents match “{query}”.'**
  String librarySearchEmpty(String query);

  /// No description provided for @libraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your documents couldn\'t be loaded.'**
  String get libraryLoadFailed;

  /// No description provided for @quickActionScanHint.
  ///
  /// In en, this message translates to:
  /// **'Use the camera'**
  String get quickActionScanHint;

  /// No description provided for @quickActionImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get quickActionImages;

  /// No description provided for @quickActionImagesHint.
  ///
  /// In en, this message translates to:
  /// **'From your gallery'**
  String get quickActionImagesHint;

  /// No description provided for @quickActionPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get quickActionPdf;

  /// No description provided for @quickActionPdfHint.
  ///
  /// In en, this message translates to:
  /// **'From your files'**
  String get quickActionPdfHint;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String dateToday(String time);

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String dateYesterday(String time);

  /// No description provided for @documentUntitled.
  ///
  /// In en, this message translates to:
  /// **'Scan · {date}'**
  String documentUntitled(String date);

  /// No description provided for @documentRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get documentRename;

  /// No description provided for @documentTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get documentTitleLabel;

  /// No description provided for @documentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Document deleted'**
  String get documentDeleted;

  /// No description provided for @documentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This document no longer exists.'**
  String get documentNotFound;

  /// No description provided for @documentConfidence.
  ///
  /// In en, this message translates to:
  /// **'{percent}% confidence'**
  String documentConfidence(int percent);

  /// No description provided for @documentWords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String documentWords(int count);

  /// No description provided for @documentRecognizingAgain.
  ///
  /// In en, this message translates to:
  /// **'Recognising again… {percent}%'**
  String documentRecognizingAgain(int percent);

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @ocrOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Everything happens on this device. Nothing is uploaded.'**
  String get ocrOnDevice;

  /// No description provided for @documentRecognizeAgain.
  ///
  /// In en, this message translates to:
  /// **'Recognise again'**
  String get documentRecognizeAgain;

  /// No description provided for @documentRecognizeAgainHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the languages and layout, then run recognition again. This replaces your edits to the text.'**
  String get documentRecognizeAgainHint;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by date'**
  String get filterByDate;

  /// No description provided for @dateAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get dateAnyTime;

  /// No description provided for @dateFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateFilterToday;

  /// No description provided for @dateLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateLast7Days;

  /// No description provided for @dateLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateLast30Days;

  /// No description provided for @dateThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get dateThisYear;

  /// No description provided for @dateCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get dateCustomRange;

  /// No description provided for @libraryResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String libraryResults(int count);

  /// No description provided for @libraryFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents match these filters.'**
  String get libraryFilterEmpty;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
