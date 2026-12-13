import 'package:ocr_scanner/features/library/data/document_repository.dart';
import 'package:ocr_scanner/features/library/domain/document.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'library_controller.g.dart';

@riverpod
class LibrarySearch extends _$LibrarySearch {
  @override
  String build() => '';

  void update(String query) => state = query.trim();
}

@riverpod
Stream<List<DocumentSummary>> documentSummaries(Ref ref) =>
    ref.watch(documentRepositoryProvider).watchSummaries(query: ref.watch(librarySearchProvider));
