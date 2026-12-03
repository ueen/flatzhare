// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cleaning_mode.dart';
import 'cleaning_task_input.dart';

part 'cleaning_plan_request.freezed.dart';
part 'cleaning_plan_request.g.dart';

@Freezed()
abstract class CleaningPlanRequest with _$CleaningPlanRequest {
  const factory CleaningPlanRequest({
    required String name,
    required CleaningMode mode,
    required List<CleaningTaskInput> tasks,
  }) = _CleaningPlanRequest;

  factory CleaningPlanRequest.fromJson(Map<String, Object?> json) =>
      _$CleaningPlanRequestFromJson(json);
}
