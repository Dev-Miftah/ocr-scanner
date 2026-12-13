import 'package:drift/drift.dart';

@DataClassName('DocumentRow')
@TableIndex(name: 'documents_updated', columns: {#updatedAt})
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PageRow')
@TableIndex(name: 'pages_document', columns: {#documentId, #position})
class Pages extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  // Relative to AppPaths.documents: the app container path can change between installs (iOS).
  TextColumn get imagePath => text()();
  TextColumn get thumbnailPath => text()();

  // The user's edited text; the original recognition stays in [resultJson].
  TextColumn get content => text()();
  TextColumn get resultJson => text()();
  TextColumn get languages => text()();
  RealColumn get meanConfidence => real()();
  IntColumn get wordCount => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
