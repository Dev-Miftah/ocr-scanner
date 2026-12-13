import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:ocr_scanner/core/database/tables.dart';
import 'package:ocr_scanner/core/storage/app_paths.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Documents, Pages])
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final path = ref.watch(appPathsProvider).database;
  final db = AppDatabase(
    driftDatabase(
      name: 'ocr_scanner',
      native: DriftNativeOptions(databasePath: () async => path),
    ),
  );
  ref.onDispose(db.close);
  return db;
}
