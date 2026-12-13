// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'ওসিআর স্ক্যানার';

  @override
  String get libraryEmptyTitle => 'আপনার প্রথম ডকুমেন্ট স্ক্যান করুন';

  @override
  String get libraryEmptyBody => 'শনাক্ত করা লেখা এখানে সংরক্ষিত থাকে, শুধু এই ডিভাইসে।';

  @override
  String get actionScan => 'স্ক্যান';

  @override
  String get actionSettings => 'সেটিংস';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsSectionAppearance => 'চেহারা';

  @override
  String get settingsTheme => 'থিম';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get settingsDynamicColor => 'ডায়নামিক রং';

  @override
  String get settingsDynamicColorSubtitle => 'ওয়ালপেপারের রং ব্যবহার করুন (অ্যান্ড্রয়েড ১২+)';

  @override
  String get settingsAppLanguage => 'অ্যাপের ভাষা';

  @override
  String get appLanguageSystem => 'সিস্টেম ডিফল্ট';

  @override
  String get settingsAbout => 'পরিচিতি';

  @override
  String get aboutDescription =>
      'অফলাইন, ওপেন-সোর্স ডকুমেন্ট স্ক্যানার, ডিভাইসেই ১০০টিরও বেশি ভাষায় ওসিআর করে। কোনো তথ্য আপনার ডিভাইসের বাইরে যায় না।';

  @override
  String get aboutSourceCode => 'সোর্স কোড';

  @override
  String get aboutLicences => 'ওপেন-সোর্স লাইসেন্স';

  @override
  String aboutVersion(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionRetry => 'আবার চেষ্টা করুন';

  @override
  String get actionCopy => 'লেখা কপি করুন';

  @override
  String get actionImportImage => 'ছবি ইমপোর্ট';

  @override
  String get copiedToClipboard => 'ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String get ocrRecognizing => 'লেখা শনাক্ত হচ্ছে…';

  @override
  String get ocrResultTitle => 'শনাক্ত করা লেখা';

  @override
  String ocrProgress(int percent) {
    return '$percent% সম্পন্ন';
  }

  @override
  String get ocrTabText => 'লেখা';

  @override
  String get ocrTabImage => 'ছবি';

  @override
  String get ocrShowBoxes => 'শব্দের বক্স দেখান';

  @override
  String get ocrLowConfidenceHint => 'লাল শব্দগুলো কম নিশ্চয়তায় শনাক্ত হয়েছে';

  @override
  String get ocrNoText => 'এই পাতায় কোনো লেখা পাওয়া যায়নি।';

  @override
  String ocrStats(int words, int confidence, String seconds) {
    return '$wordsটি শব্দ · $confidence% নিশ্চয়তা · $seconds সেকেন্ড';
  }

  @override
  String ocrWordInfo(String word, int confidence) {
    return '“$word” · $confidence% নিশ্চয়তা';
  }

  @override
  String errorModelMissing(String models) {
    return 'ভাষার মডেল নেই: $models। ভাষা ব্যবস্থাপনা থেকে ডাউনলোড করুন।';
  }

  @override
  String get errorCancelled => 'বাতিল করা হয়েছে।';

  @override
  String get errorUnsupportedFormat => 'এই ফাইল ফরম্যাট এই ডিভাইসে খোলা যায় না।';

  @override
  String get errorDiskFull => 'পর্যাপ্ত জায়গা নেই। কিছু জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get errorNetwork => 'নেটওয়ার্ক সমস্যা। সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get errorChecksum => 'ডাউনলোড নষ্ট হয়েছিল এবং মুছে ফেলা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errorCameraPermission => 'ডকুমেন্ট স্ক্যান করতে ক্যামেরার অনুমতি দরকার।';

  @override
  String errorUnexpected(String error) {
    return 'কিছু একটা সমস্যা হয়েছে: $error';
  }

  @override
  String get actionDelete => 'মুছুন';

  @override
  String get actionDownload => 'ডাউনলোড';

  @override
  String get actionDone => 'ঠিক আছে';

  @override
  String get actionLanguages => 'ওসিআর ভাষা';

  @override
  String get languagesTitle => 'ওসিআর ভাষা';

  @override
  String get languagesSearchHint => '১৬০+ ভাষা ও লিপি খুঁজুন';

  @override
  String get languagesNoMatch => 'খোঁজের সাথে কোনো ভাষা মেলেনি।';

  @override
  String get languagesFilterAll => 'সব';

  @override
  String get languagesFilterInstalled => 'ইনস্টল করা';

  @override
  String get languagesFilterScripts => 'লিপি';

  @override
  String get languagesFilterHistorical => 'ঐতিহাসিক';

  @override
  String get qualityFast => 'দ্রুত';

  @override
  String get qualityStandard => 'সাধারণ';

  @override
  String get qualityBest => 'সেরা';

  @override
  String get qualityFastHint => 'ছোট ও দ্রুত। স্পষ্ট ছাপা লেখার জন্য ভালো।';

  @override
  String get qualityStandardHint => 'বড় মডেল, পুরোনো ইঞ্জিনসহ।';

  @override
  String get qualityBestHint => 'সবচেয়ে নির্ভুল ও ধীর। কঠিন স্ক্যানের জন্য সেরা।';

  @override
  String get languagesBundled => 'অ্যাপের সাথে';

  @override
  String languagesInstalledAs(String qualities) {
    return 'ইনস্টল করা: $qualities';
  }

  @override
  String get languagesUnavailable => 'পাওয়া যায় না';

  @override
  String languagesLargeDownload(String size) {
    return 'এই মডেলটি $size। এখন ডাউনলোড করবেন?';
  }

  @override
  String languagesDeleteTitle(String language) {
    return '$language মুছবেন?';
  }

  @override
  String languagesDeleteBody(String size) {
    return 'এতে $size জায়গা খালি হবে। পরে আবার ডাউনলোড করা যাবে।';
  }

  @override
  String get ocrLanguagesTitle => 'শনাক্তকরণের ভাষা';

  @override
  String get ocrLanguagesHint => 'পাতার সব ভাষা বেছে নিন। প্রথমটি প্রধান ভাষা।';

  @override
  String get ocrLanguagesGetMore => 'আরও ভাষা ডাউনলোড করুন';

  @override
  String get actionGetLanguages => 'ভাষা নিন';

  @override
  String get psmAuto => 'স্বয়ংক্রিয় লেআউট';

  @override
  String get psmSingleColumn => 'এক কলাম';

  @override
  String get psmSingleBlock => 'এক ব্লক';

  @override
  String get psmSparse => 'ছড়ানো লেখা';

  @override
  String get psmSingleLine => 'এক লাইন';

  @override
  String ocrScriptDetected(String script, String languages) {
    return '$script লিপি পাওয়া গেছে। ভালো ফলের জন্য $languages যোগ করুন।';
  }

  @override
  String get actionNewScan => 'নতুন স্ক্যান';

  @override
  String get actionDiscard => 'বাতিল করুন';

  @override
  String get addFromCamera => 'ক্যামেরা দিয়ে স্ক্যান';

  @override
  String get addFromImages => 'ছবি আনুন';

  @override
  String get addFromPdf => 'PDF আনুন';

  @override
  String editorTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পাতা',
      zero: 'কোনো পাতা নেই',
    );
    return '$_temp0';
  }

  @override
  String editorPageLabel(int number) {
    return 'পাতা $number';
  }

  @override
  String get editorCrop => 'ক্রপ';

  @override
  String get editorRotate => 'ঘোরান';

  @override
  String get editorFilter => 'ফিল্টার';

  @override
  String get editorAddPage => 'পাতা যোগ করুন';

  @override
  String get editorRecognize => 'লেখা শনাক্ত করুন';

  @override
  String get editorProcessing => 'প্রক্রিয়া চলছে…';

  @override
  String get editorEmptyTitle => 'এখনও কোনো পাতা নেই';

  @override
  String get editorEmptyBody => 'শুরু করতে পাতা স্ক্যান করুন বা আনুন।';

  @override
  String get editorDiscardTitle => 'এই স্ক্যান বাতিল করবেন?';

  @override
  String get editorDiscardBody => 'পাতাগুলো সংরক্ষণ করা হয়নি, হারিয়ে যাবে।';

  @override
  String get editorDeletePageTitle => 'এই পাতা মুছবেন?';

  @override
  String get filterOriginal => 'আসল';

  @override
  String get filterGrayscale => 'ধূসর';

  @override
  String get filterBlackWhite => 'সাদা-কালো';

  @override
  String get filterEnhanced => 'উন্নত';

  @override
  String get filterApplyToAll => 'সব পাতায় প্রয়োগ করুন';

  @override
  String get cropTitle => 'কোণ ঠিক করুন';

  @override
  String get cropDetect => 'কিনারা খুঁজুন';

  @override
  String get cropWholeImage => 'পুরো ছবি';

  @override
  String get cropNoEdges => 'নথির কিনারা পাওয়া যায়নি';

  @override
  String get cameraFlashOff => 'ফ্ল্যাশ বন্ধ';

  @override
  String get cameraFlashAuto => 'ফ্ল্যাশ স্বয়ংক্রিয়';

  @override
  String get cameraFlashOn => 'ফ্ল্যাশ চালু';

  @override
  String get cameraTorch => 'টর্চ';

  @override
  String get cameraAutoCapture => 'স্বয়ংক্রিয় ছবি';

  @override
  String get cameraCapture => 'ছবি তুলুন';

  @override
  String get cameraLooking => 'নথি খোঁজা হচ্ছে…';

  @override
  String get cameraHoldSteady => 'স্থির রাখুন…';

  @override
  String get cameraUnavailable => 'এই ডিভাইসে কোনো ক্যামেরা নেই।';

  @override
  String get librarySubtitle => 'স্ক্যান করুন, লেখা শনাক্ত করুন, অফলাইনে রাখুন।';

  @override
  String get librarySearchHint => 'আপনার ডকুমেন্ট খুঁজুন';

  @override
  String get libraryRecent => 'সাম্প্রতিক';

  @override
  String librarySearchEmpty(String query) {
    return '“$query” এর সাথে কোনো ডকুমেন্ট মেলেনি।';
  }

  @override
  String get libraryLoadFailed => 'আপনার ডকুমেন্টগুলো লোড করা যায়নি।';

  @override
  String get quickActionScanHint => 'ক্যামেরা ব্যবহার করুন';

  @override
  String get quickActionImages => 'ছবি';

  @override
  String get quickActionImagesHint => 'গ্যালারি থেকে';

  @override
  String get quickActionPdf => 'PDF';

  @override
  String get quickActionPdfHint => 'ফাইল থেকে';

  @override
  String dateToday(String time) {
    return 'আজ, $time';
  }

  @override
  String dateYesterday(String time) {
    return 'গতকাল, $time';
  }

  @override
  String documentUntitled(String date) {
    return 'স্ক্যান · $date';
  }

  @override
  String get documentRename => 'নাম পরিবর্তন';

  @override
  String get documentTitleLabel => 'শিরোনাম';

  @override
  String get documentDeleted => 'ডকুমেন্ট মুছে ফেলা হয়েছে';

  @override
  String get documentNotFound => 'এই ডকুমেন্টটি আর নেই।';

  @override
  String documentConfidence(int percent) {
    return '$percent% নির্ভরযোগ্যতা';
  }

  @override
  String documentWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countটি শব্দ');
    return '$_temp0';
  }

  @override
  String documentRecognizingAgain(int percent) {
    return 'আবার শনাক্ত করা হচ্ছে… $percent%';
  }

  @override
  String get actionUndo => 'ফিরিয়ে আনুন';

  @override
  String get actionSave => 'সংরক্ষণ';

  @override
  String get ocrOnDevice => 'সবকিছু এই ডিভাইসেই হয়। কিছুই আপলোড হয় না।';

  @override
  String get documentRecognizeAgain => 'আবার শনাক্ত করুন';

  @override
  String get documentRecognizeAgainHint =>
      'ভাষা ও লেআউট বেছে নিয়ে আবার শনাক্ত করুন। এতে লেখায় আপনার পরিবর্তনগুলো মুছে যাবে।';

  @override
  String get filterByDate => 'তারিখ অনুযায়ী ফিল্টার';

  @override
  String get dateAnyTime => 'যেকোনো সময়';

  @override
  String get dateFilterToday => 'আজ';

  @override
  String get dateLast7Days => 'গত ৭ দিন';

  @override
  String get dateLast30Days => 'গত ৩০ দিন';

  @override
  String get dateThisYear => 'এই বছর';

  @override
  String get dateCustomRange => 'নির্দিষ্ট সময়সীমা…';

  @override
  String libraryResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$countটি ফলাফল');
    return '$_temp0';
  }

  @override
  String get libraryFilterEmpty => 'এই ফিল্টারে কোনো ডকুমেন্ট মেলেনি।';
}
