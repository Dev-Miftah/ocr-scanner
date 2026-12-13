import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:ocr_scanner/features/library/domain/history_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_controller.g.dart';

@riverpod
class LibraryFilter extends _$LibraryFilter {
  @override
  HistoryFilter build() => const HistoryFilter();

  // [untitledLabel] is the localised placeholder shown for documents without a title.
  void setQuery(String query, {String untitledLabel = ''}) {
    final term = query.trim();
    final label = untitledLabel.trim().toLowerCase();
    state = state.copyWith(
      query: term,
      includeUntitled: term.isNotEmpty && label.isNotEmpty && label.contains(term.toLowerCase()),
    );
  }

  void setDate(DateFilter date) => state = state.copyWith(date: date);
}

@riverpod
Stream<List<DocumentSummary>> documentSummaries(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  final bounds = filter.date.resolve(DateTime.now());
  return ref
      .watch(documentRepositoryProvider)
      .watchSummaries(
        query: filter.query,
        from: bounds.from,
        to: bounds.to,
        includeUntitled: filter.includeUntitled,
      );
}
