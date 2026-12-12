import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/features/scanner/data/page_importer.dart';
import 'package:ocr_scanner/features/scanner/data/page_source_store.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/scan_fakes.dart';

void main() {
  late ProviderContainer container;
  late FakePageImporter importer;
  late FakeStore store;

  ScanSessionController controller() => container.read(scanSessionControllerProvider.notifier);
  ScanSession session() => container.read(scanSessionControllerProvider);
  List<String> ids() => [for (final p in session().pages) p.id];

  setUp(() async {
    importer = FakePageImporter();
    store = FakeStore();
    container = ProviderContainer(
      overrides: [
        ...await baseOverrides(),
        pageImporterProvider.overrideWithValue(importer),
        pageSourceStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
  });

  test('imports files in order with the default filter', () async {
    await controller().importFiles(['a.jpg', 'b.pdf']);
    expect(ids(), ['a.jpg#0', 'b.pdf#0', 'b.pdf#1']);
    expect(session().pages.first.filter, ImageFilter.enhanced);
    expect(session().isBusy, isFalse);
  });

  test('records failures and keeps going', () async {
    await controller().importFiles(['broken', 'a.jpg']);
    expect(ids(), ['a.jpg#0']);
    expect(session().failure, isA<UnsupportedFormatFailure>());
    controller().clearFailure();
    expect(session().failure, isNull);
  });

  test('edits pages without touching others', () async {
    await controller().importFiles(['a.jpg', 'b.jpg', 'c.jpg']);
    controller()
      ..rotate('b.jpg#0')
      ..setFilter('c.jpg#0', ImageFilter.blackWhite)
      ..reorder(2, 0);
    expect(ids(), ['c.jpg#0', 'a.jpg#0', 'b.jpg#0']);
    expect(session().pages[2].quarterTurns, 1);
    expect(session().pages[0].filter, ImageFilter.blackWhite);
    expect(session().pages[1].filter, ImageFilter.enhanced);

    controller().setFilterForAll(ImageFilter.grayscale);
    expect(session().pages.map((p) => p.filter).toSet(), {ImageFilter.grayscale});

    await controller().remove('a.jpg#0');
    expect(ids(), ['c.jpg#0', 'b.jpg#0']);
    expect(store.deleted, ['/tmp/a.jpg#0.jpg']);
  });

  test('clear drops pages that finish importing afterwards', () async {
    final gate = importer.gates['slow.jpg'] = Completer<void>();
    final pending = controller().importFiles(['slow.jpg']);
    await Future<void>.delayed(Duration.zero);
    expect(session().isBusy, isTrue);

    await controller().clear();
    gate.complete();
    await pending;
    expect(session().pages, isEmpty);
    expect(session().isBusy, isFalse);
    expect(store.cleared, 1);
  });
}
