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
}
