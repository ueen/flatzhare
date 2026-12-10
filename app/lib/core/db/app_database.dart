import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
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

  /// [load] now and again after every write to [tables].
  ///
  /// Listens to drift's table updates rather than watching a query: a query
  /// stream drops a result equal to the last one, and on the web that hid
  /// local changes until the next sync replaced the whole table.
  Stream<T> watchTables<T>(
    Iterable<ResultSetImplementation<dynamic, dynamic>> tables,
    Future<T> Function() load,
  ) {
    StreamSubscription<void>? updates;
    late final StreamController<void> ticks;
    ticks = StreamController<void>(
      onListen: () {
        // Listen first, so a write during the first read is not missed.
        updates = tableUpdates(
          TableUpdateQuery.onAllTables(tables),
        ).listen((_) => ticks.add(null));
        ticks.add(null);
      },
      onCancel: () => updates?.cancel(),
    );
    return ticks.stream.asyncMap((_) => load());
  }

  Future<void> setMeta(String key, String value) => into(
    cacheMeta,
  ).insertOnConflictUpdate(CacheMetaCompanion.insert(key: key, value: value));

  /// Drops every cached row (after leaving the flat or before joining one).
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
