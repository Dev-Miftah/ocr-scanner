import 'package:flutter/foundation.dart';

enum DatePreset { anyTime, today, last7Days, last30Days, thisYear, custom }

typedef DateBounds = ({DateTime? from, DateTime? to});

@immutable
class DateFilter {
  const new _(this.preset, [this.firstDay, this.lastDay]);

  // Whole local days, both inclusive.
  factory custom(DateTime firstDay, DateTime lastDay) =>
      DateFilter._(DatePreset.custom, _day(firstDay), _day(lastDay));

  static const anyTime = DateFilter._(DatePreset.anyTime);
  static const today = DateFilter._(DatePreset.today);
  static const last7Days = DateFilter._(DatePreset.last7Days);
  static const last30Days = DateFilter._(DatePreset.last30Days);
  static const thisYear = DateFilter._(DatePreset.thisYear);
  static const List<DateFilter> presets = [anyTime, today, last7Days, last30Days, thisYear];

  final DatePreset preset;
  final DateTime? firstDay;
  final DateTime? lastDay;

  bool get isActive => preset != DatePreset.anyTime;

  // A half-open range [from, to). Built from calendar fields, not Durations, so a day across a
  // DST change still starts at local midnight.
  DateBounds resolve(DateTime now) {
    final y = now.year;
    final m = now.month;
    final d = now.day;
    final tomorrow = DateTime(y, m, d + 1);
    return switch (preset) {
      DatePreset.anyTime => (from: null, to: null),
      DatePreset.today => (from: DateTime(y, m, d), to: tomorrow),
      DatePreset.last7Days => (from: DateTime(y, m, d - 6), to: tomorrow),
      DatePreset.last30Days => (from: DateTime(y, m, d - 29), to: tomorrow),
      DatePreset.thisYear => (from: DateTime(y), to: DateTime(y + 1)),
      DatePreset.custom => (
        from: firstDay,
        to: DateTime(lastDay!.year, lastDay!.month, lastDay!.day + 1),
      ),
    };
  }

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

  @override
  bool operator ==(Object other) =>
      other is DateFilter &&
      other.preset == preset &&
      other.firstDay == firstDay &&
      other.lastDay == lastDay;

  @override
  int get hashCode => Object.hash(preset, firstDay, lastDay);
}

@immutable
class HistoryFilter {
  const new({this.query = '', this.date = DateFilter.anyTime, this.includeUntitled = false});

  final String query;
  final DateFilter date;

  // Untitled documents show a placeholder name that isn't stored, so a query matching that
  // placeholder has to ask for them explicitly.
  final bool includeUntitled;

  bool get isActive => query.isNotEmpty || date.isActive;

  HistoryFilter copyWith({String? query, DateFilter? date, bool? includeUntitled}) => HistoryFilter(
    query: query ?? this.query,
    date: date ?? this.date,
    includeUntitled: includeUntitled ?? this.includeUntitled,
  );

  @override
  bool operator ==(Object other) =>
      other is HistoryFilter &&
      other.query == query &&
      other.date == date &&
      other.includeUntitled == includeUntitled;

  @override
  int get hashCode => Object.hash(query, date, includeUntitled);
}
