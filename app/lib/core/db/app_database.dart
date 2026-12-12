import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// Cached to-dos: a copy of what the API returned, so the tab opens instantly
/// and stays readable offline. The server is the source of truth.
@DataClassName('CachedTodo')
class CachedTodos extends Table {
  TextColumn get id => text()();
  TextColumn get body => text().named('text')();
  BoolColumn get priority => boolean()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get doneAt => dateTime().nullable()();
  TextColumn get doneBy => text().nullable()();
  DateTimeColumn get sortAt => dateTime().nullable()();
  IntColumn get version => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Small values that belong to the cache (e.g. settings the server sent).
class CacheMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The device's local cache. Everything in it can be thrown away and refetched;
/// it is cleared when this device leaves the flat.
@DriftDatabase(tables: [CachedTodos, CacheMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 2;

  /// The cache is disposable: on a schema change, start empty and refetch.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      for (final table in allTables) {
        await m.deleteTable(table.actualTableName);
        await m.createTable(table);
      }
    },
  );

  static QueryExecutor _open() => driftDatabase(
    name: 'flatzhare',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );

  Future<void> setMeta(String key, String value) => into(
    cacheMeta,
  ).insertOnConflictUpdate(CacheMetaCompanion.insert(key: key, value: value));

  Future<String?> readMeta(String key) async => (await (select(
    cacheMeta,
  )..where((m) => m.key.equals(key))).getSingleOrNull())?.value;

  final _cleared = StreamController<void>.broadcast(sync: true);

  /// Fires when [clearAll] starts, so values kept in memory are dropped too.
  Stream<void> get cleared => _cleared.stream;

  /// Drops every cached row (after leaving the flat or before joining one).
  /// Never waits long: a broken cache must not block leaving or joining.
  Future<void> clearAll() async {
    _cleared.add(null);
    try {
      await transaction(() async {
        for (final table in allTables) {
          await delete(table).go();
        }
      }).timeout(const Duration(seconds: 5));
    } on Object catch (e) {
      debugPrint('Local cache not cleared: $e');
    }
  }

  @override
  Future<void> close() async {
    await _cleared.close();
    await super.close();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
