import 'package:flutter/foundation.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/features/scanner/data/page_importer.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:ocr_scanner/features/scanner/domain/scan_page.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_session_controller.g.dart';

@immutable
class ScanSession {
  const new({this.pages = const [], this.pending = 0, this.failure});

  final List<ScanPage> pages;

  // Captures and files still being decoded; pages appear as each one finishes.
  final int pending;

  // The latest import failure, until the UI has shown it.
  final AppFailure? failure;

  bool get isBusy => pending > 0;

  ScanSession copyWith({List<ScanPage>? pages, int? pending, AppFailure? Function()? failure}) =>
      ScanSession(
        pages: pages ?? this.pages,
        pending: pending ?? this.pending,
        failure: failure != null ? failure() : this.failure,
      );
}

// The scan being captured and edited. It lives until it is saved or discarded.
@Riverpod(keepAlive: true)
class ScanSessionController extends _$ScanSessionController {
  // Bumped by clear() so imports still running for a discarded scan are dropped.
  var _generation = 0;

  @override
  ScanSession build() => const ScanSession();

  PageImporter get _importer => ref.read(pageImporterProvider);

  ImageFilter get _defaultFilter => ref.read(settingsControllerProvider).defaultFilter;

  Future<void> importFiles(List<String> paths) async {
    for (final path in paths) {
      await _track((generation) async {
        await for (final page in _importer.importFile(path, filter: _defaultFilter)) {
          if (generation != _generation) return;
          _append(page);
        }
      });
    }
  }

  Future<void> addCapture(String photoPath, {Quad? hint}) => _track((generation) async {
    final page = await _importer.importCapture(photoPath, filter: _defaultFilter, hint: hint);
    if (generation == _generation) _append(page);
  });

  void replacePage(ScanPage page) => state = state.copyWith(
    pages: [
      for (final p in state.pages)
        if (p.id == page.id) page else p,
    ],
  );

  void rotate(String id) {
    final page = _find(id);
    if (page != null) replacePage(page.rotatedClockwise());
  }

  void setFilter(String id, ImageFilter filter) {
    final page = _find(id);
    if (page != null) replacePage(page.copyWith(filter: filter));
  }

  void setFilterForAll(ImageFilter filter) =>
      state = state.copyWith(pages: [for (final p in state.pages) p.copyWith(filter: filter)]);

  void reorder(int oldIndex, int newIndex) {
    final pages = [...state.pages];
    pages.insert(newIndex, pages.removeAt(oldIndex));
    state = state.copyWith(pages: pages);
  }

  Future<void> remove(String id) async {
    final page = _find(id);
    if (page == null) return;
    state = state.copyWith(pages: [...state.pages]..remove(page));
    await ref.read(pageSourceStoreProvider).delete(page.sourcePath);
  }

  void clearFailure() => state = state.copyWith(failure: () => null);

  Future<void> clear() async {
    _generation++;
    state = const ScanSession();
    await ref.read(pageSourceStoreProvider).clear();
  }

  ScanPage? _find(String id) => state.pages.where((p) => p.id == id).firstOrNull;

  void _append(ScanPage page) => state = state.copyWith(pages: [...state.pages, page]);

  Future<void> _track(Future<void> Function(int generation) work) async {
    final generation = _generation;
    state = state.copyWith(pending: state.pending + 1);
    try {
      await work(generation);
    } on Object catch (e, stack) {
      reportError(e, stack, context: 'while importing pages');
      if (generation == _generation) state = state.copyWith(failure: () => AppFailure.from(e));
    } finally {
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(pending: state.pending - 1);
      }
    }
  }
}
