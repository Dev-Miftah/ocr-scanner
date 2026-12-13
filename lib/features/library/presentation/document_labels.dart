import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';

extension DocumentLabels on BuildContext {
  String get _locale => Localizations.localeOf(this).toLanguageTag();

  String documentTitle(String title, DateTime createdAt) =>
      title.isEmpty ? l10n.documentUntitled(DateFormat.yMMMd(_locale).format(createdAt)) : title;

  String relativeDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final time = DateFormat.jm(_locale).format(date);
    // Rounded because a day across a DST change is 23 or 25 hours long.
    final days = (DateUtils.dateOnly(reference).difference(DateUtils.dateOnly(date)).inHours / 24)
        .round();
    if (days == 0) return l10n.dateToday(time);
    if (days == 1) return l10n.dateYesterday(time);
    final format = date.year == reference.year
        ? DateFormat.MMMd(_locale)
        : DateFormat.yMMMd(_locale);
    return format.format(date);
  }

  String fullDate(DateTime date) => DateFormat.yMMMd(_locale).add_jm().format(date);

  String languagesLabel(List<String> languages) => languages.join(' + ');
}
