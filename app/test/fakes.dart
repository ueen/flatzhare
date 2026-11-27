import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flatzhare/features/sync/application/sync_controller.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mocktail/mocktail.dart';

class MockFlatRepository extends Mock implements FlatRepository {}

class MockTodoRepository extends Mock implements TodoRepository {}

class MockSyncController extends Mock implements SyncController {}

/// Overrides for pumping the whole app: [repo] for the flat, no network sync,
/// and an empty to-do list (or [todos]).
List<Override> appOverrides(
  FlatRepository repo, {
  List<Todo> todos = const [],
}) {
  final sync = MockSyncController();
  when(sync.sync).thenAnswer((_) async {});
  when(sync.syncAll).thenAnswer((_) async {});
  return [
    flatRepositoryProvider.overrideWithValue(repo),
    syncControllerProvider.overrideWithValue(sync),
    todoListProvider.overrideWith(
      (ref) => Stream.value(TodoList(items: todos, doneRetentionDays: 7)),
    ),
  ];
}

final _t = DateTime.utc(2026, 11, 27);

Member member(String id, String name, {int version = 1}) => Member(
  id: id,
  name: name,
  status: MemberStatus.present,
  awayFrom: null,
  awayUntil: null,
  joinedAt: _t,
  updatedAt: _t,
  version: version,
);

FlatState flatState({
  String code = 'tulip-otter-maple-crane',
  int version = 1,
}) => FlatState(
  meId: 'me',
  flat: Flat(
    id: 'flat',
    code: code,
    joinUrl: 'https://flatzhare.test/join/$code',
    createdAt: _t,
    updatedAt: _t,
    version: version,
  ),
  members: [member('me', 'Anna'), member('jonas', 'Jonas')],
);

CodeReservation reservation(String code) =>
    CodeReservation(code: code, expiresAt: _t.add(const Duration(hours: 1)));

Todo todo(
  String id,
  String text, {
  bool priority = false,
  DateTime? createdAt,
  DateTime? doneAt,
  String? assigneeId,
  String? createdBy = 'me',
  String? doneBy,
  int version = 1,
}) => Todo(
  id: id,
  text: text,
  priority: priority,
  assigneeId: assigneeId,
  createdBy: createdBy,
  createdAt: createdAt ?? _t,
  updatedAt: createdAt ?? _t,
  doneAt: doneAt,
  doneBy: doneBy ?? (doneAt == null ? null : 'me'),
  version: version,
);
