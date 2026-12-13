import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_scanner/features/library/domain/history_filter.dart';

void main() {
  final now = DateTime(2026, 12, 13, 17, 40);

  test('presets resolve to whole local days', () {
    expect(DateFilter.anyTime.resolve(now), (from: null, to: null));
    expect(DateFilter.today.resolve(now), (
      from: DateTime(2026, 12, 13),
      to: DateTime(2026, 12, 14),
    ));
    expect(DateFilter.last7Days.resolve(now), (
      from: DateTime(2026, 12, 7),
      to: DateTime(2026, 12, 14),
    ));
    expect(DateFilter.last30Days.resolve(now).from, DateTime(2026, 11, 14));
    expect(DateFilter.thisYear.resolve(now), (from: DateTime(2026), to: DateTime(2027)));
  });

  test('a custom range includes its last day and ignores the time of day', () {
    final filter = DateFilter.custom(DateTime(2026, 12, 2, 15), DateTime(2026, 12, 3, 8));
    expect(filter.resolve(now), (from: DateTime(2026, 12, 2), to: DateTime(2026, 12, 4)));
    expect(filter, DateFilter.custom(DateTime(2026, 12, 2), DateTime(2026, 12, 3)));
  });

  test('ranges cross month and year boundaries by calendar, not by hours', () {
    final newYear = DateTime(2027, 1, 2, 0, 30);
    expect(DateFilter.last7Days.resolve(newYear).from, DateTime(2026, 12, 27));
    expect(DateFilter.today.resolve(DateTime(2026, 4, 30, 23)).to, DateTime(2026, 5));
  });

  test('a filter is active once it narrows anything', () {
    expect(const HistoryFilter().isActive, isFalse);
    expect(const HistoryFilter(query: 'x').isActive, isTrue);
    expect(const HistoryFilter(date: DateFilter.today).isActive, isTrue);
  });
}
