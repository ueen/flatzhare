// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/assign_task_request.dart';
import '../models/cleaning_history.dart';
import '../models/cleaning_overview.dart';
import '../models/cleaning_plan.dart';
import '../models/cleaning_plan_request.dart';
import '../models/complete_task_request.dart';
import '../models/tally.dart';
import '../models/tally_mark_request.dart';
import '../models/tally_mark_result.dart';
import '../models/tally_request.dart';

part 'cleaning_client.g.dart';

@RestApi()
abstract class CleaningClient {
  factory CleaningClient(Dio dio, {String? baseUrl}) = _CleaningClient;

  /// All cleaning plans with their tasks.
  ///
  /// Everything the Cleaning tab shows. Before answering, the server (re)assigns rotation tasks.
  /// whose assignee is away on the due date, has left, or is not set yet.
  ///
  /// **Rotation** plans: each task has an assignee, picked by the fairness rule: the member who.
  /// is home on the due date and has done the least effort compared with their fair share.
  /// over the **last 4 weeks** (all tasks done in the flat while they were home, divided among.
  /// who was home; a small task counts a third). Older tasks no longer count, so a missed or.
  /// covered month evens out and is then forgotten.
  /// Ties go to the member who did this task longest ago. An overdue task stays with its.
  /// assignee; anyone can still do it, and the effort counts for whoever did it.
  ///
  /// **Pool** plans: no assignees. A task is `done` until its own next due date or until every.
  /// task of the plan is done (then a new round starts and all tasks are open again).
  @GET('/cleaning')
  Future<CleaningOverview> getCleaning();

  /// Who did which cleaning task, and the share per member.
  ///
  /// The tasks done in the last `days` days (today included), newest first, at most 500, and.
  /// per member the effort they did next to their fair share. The fair share uses the same.
  /// rule as the rotation: each task's effort is divided among everyone who was home that day.
  /// (a small task counts a third). Unlike the rotation, which only looks at the last 4 weeks,.
  /// the history can cover up to a year, so it also shows who often helps out.
  /// Tasks of deleted plans stay in the history; undone tasks don't count.
  ///
  /// [days] - How many days back, today included. Default 28.
  @GET('/cleaning/history')
  Future<CleaningHistory> getCleaningHistory({@Query('days') int? days = 28});

  /// Add a cleaning plan with its tasks.
  ///
  /// At most 10 plans per flat and 30 tasks per plan.
  @POST('/cleaning/plans')
  Future<CleaningPlan> createCleaningPlan({
    @Body() required CleaningPlanRequest body,
  });

  /// Edit a plan and its tasks.
  ///
  /// Replaces the plan's name, mode and task list. Tasks with an `id` are updated, tasks without.
  /// one are added, and tasks left out are removed (their history stays). Changing a task's.
  /// schedule recomputes its due date (or set `next_due`); other edits keep it.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/cleaning/plans/{planId}')
  Future<CleaningPlan> updateCleaningPlan({
    @Path('planId') required String planId,
    @Body() required CleaningPlanRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Delete a plan.
  ///
  /// The plan and its tasks disappear; what was done still counts for fairness.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/cleaning/plans/{planId}')
  Future<void> deleteCleaningPlan({
    @Path('planId') required String planId,
    @Header('If-Match') String? ifMatch,
  });

  /// Mark a task as done.
  ///
  /// Records who did it (default: the caller) today, moves the due date on and, in rotation.
  /// plans, picks the next assignee. Send the task's `version` as `If-Match`, so two people.
  /// ticking at once get a `409` instead of a double entry. A task is done at most once a day:.
  /// a second time on the same day is a `409` with code `already_done`.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @POST('/cleaning/tasks/{taskId}/done')
  Future<CleaningPlan> completeCleaningTask({
    @Path('taskId') required String taskId,
    @Header('If-Match') String? ifMatch,
    @Body() CompleteTaskRequest? body,
  });

  /// Hand over a rotation task (old apps only).
  ///
  /// Sets who does the task this time. Logged; does not change fairness until it is done. Kept for app versions up to 0.7: since then, taking over a task means doing it, which is `POST /cleaning/tasks/{taskId}/complete`.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @Deprecated('This method is marked as deprecated')
  @POST('/cleaning/tasks/{taskId}/assign')
  Future<CleaningPlan> assignCleaningTask({
    @Path('taskId') required String taskId,
    @Body() required AssignTaskRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Undo "done".
  ///
  /// Takes back a task's latest "done" (due date, assignee and round go back to what they were).
  /// Only the latest one of a task can be undone; an older one answers `409`.
  @DELETE('/cleaning/completions/{completionId}')
  Future<CleaningPlan> undoCleaningCompletion({
    @Path('completionId') required String completionId,
  });

  /// Add a tally list (Strichliste).
  ///
  /// A tally counts how often each person did a small recurring chore (e.g. emptying the.
  /// dishwasher). Rolling (the default) counts the last 7 days, or the last 4 weeks from Monday;.
  /// otherwise counts start from zero every week (Monday) or every month. At most 20 per flat.
  @POST('/cleaning/tallies')
  Future<Tally> createTally({@Body() required TallyRequest body});

  /// Rename a tally or change how it counts.
  ///
  /// Without `rolling` the tally keeps its current setting (apps up to 0.7).
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/cleaning/tallies/{tallyId}')
  Future<Tally> updateTally({
    @Path('tallyId') required String tallyId,
    @Body() required TallyRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Delete a tally.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/cleaning/tallies/{tallyId}')
  Future<void> deleteTally({
    @Path('tallyId') required String tallyId,
    @Header('If-Match') String? ifMatch,
  });

  /// Start the counts again at zero.
  ///
  /// Strokes made before now no longer count, neither now nor as the period before. They are kept, not deleted.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @POST('/cleaning/tallies/{tallyId}/reset')
  Future<Tally> resetTally({
    @Path('tallyId') required String tallyId,
    @Header('If-Match') String? ifMatch,
  });

  /// Add a stroke.
  ///
  /// Counts one more for `member_id` (default the caller) today.
  @POST('/cleaning/tallies/{tallyId}/marks')
  Future<TallyMarkResult> addTallyMark({
    @Path('tallyId') required String tallyId,
    @Body() TallyMarkRequest? body,
  });

  /// Take a stroke back.
  ///
  /// Takes back the latest stroke of `member_id` (default the caller) that counts now. 404 when they have none.
  @POST('/cleaning/tallies/{tallyId}/marks/remove')
  Future<Tally> removeTallyMark({
    @Path('tallyId') required String tallyId,
    @Body() TallyMarkRequest? body,
  });
}
