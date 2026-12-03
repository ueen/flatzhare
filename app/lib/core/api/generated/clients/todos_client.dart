// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_todo_request.dart';
import '../models/move_todo_request.dart';
import '../models/todo.dart';
import '../models/todo_list.dart';
import '../models/update_todo_request.dart';

part 'todos_client.g.dart';

@RestApi()
abstract class TodosClient {
  factory TodosClient(Dio dio, {String? baseUrl}) = _TodosClient;

  /// The flat's to-dos.
  ///
  /// Open to-dos and those done in the last `done_retention_days` days; older done ones are.
  /// deleted. Order: open before done; priority first, then by sort time, latest first; done.
  /// ones by `done_at`, newest first. The sort time of an open to-do is its `sort_at` when.
  /// someone moved it by hand, otherwise `created_at` moved forward by whole weeks of its age.
  /// (`created_at + 7 days × floor(age / 7 days)`), so an old to-do comes back to the top once a.
  /// week until it is done.
  @GET('/todos')
  Future<TodoList> listTodos();

  /// Add a to-do
  @POST('/todos')
  Future<Todo> createTodo({@Body() required CreateTodoRequest body});

  /// Edit, tick off or reopen a to-do.
  ///
  /// Replaces the editable fields (send them all; the client has the whole to-do). `done: true`.
  /// records who ticked it off and when; `done: false` reopens it.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/todos/{todoId}')
  Future<Todo> updateTodo({
    @Path('todoId') required String todoId,
    @Body() required UpdateTodoRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Delete a to-do.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/todos/{todoId}')
  Future<void> deleteTodo({
    @Path('todoId') required String todoId,
    @Header('If-Match') String? ifMatch,
  });

  /// Move a to-do by hand.
  ///
  /// Pins the to-do at `sort_at` (the client picks a time between the sort times of its new.
  /// neighbours). A moved to-do no longer comes back to the top every week.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/todos/{todoId}/position')
  Future<Todo> moveTodo({
    @Path('todoId') required String todoId,
    @Body() required MoveTodoRequest body,
    @Header('If-Match') String? ifMatch,
  });
}
