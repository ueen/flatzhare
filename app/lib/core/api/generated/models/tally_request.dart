// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'tally_period.dart';

part 'tally_request.freezed.dart';
part 'tally_request.g.dart';

@Freezed()
abstract class TallyRequest with _$TallyRequest {
  const factory TallyRequest({
    required String name,
    required TallyPeriod period,

    /// Default true when created; on update, unchanged when left out.
    bool? rolling,
  }) = _TallyRequest;

  factory TallyRequest.fromJson(Map<String, Object?> json) =>
      _$TallyRequestFromJson(json);
}
