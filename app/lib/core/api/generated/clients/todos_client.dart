// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_todo_request.dart';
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
  /// deleted. Order: open before done; priority first, then newest first; done ones by.
  /// `done_at`, newest first.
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
}
