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
  String get libraryTitle => 'ডকুমেন্ট';

  @override
  String get libraryEmptyTitle => 'এখনো কোনো ডকুমেন্ট নেই';

  @override
  String get libraryEmptyBody =>
      'শুরু করতে একটি পাতা স্ক্যান করুন অথবা ছবি বা পিডিএফ ইমপোর্ট করুন।';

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
}
