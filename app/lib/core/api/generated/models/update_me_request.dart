// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'member_status.dart';
import 'nullable_date.dart';

part 'update_me_request.freezed.dart';
part 'update_me_request.g.dart';

@Freezed()
abstract class UpdateMeRequest with _$UpdateMeRequest {
  const factory UpdateMeRequest({
    String? name,
    MemberStatus? status,
    @JsonKey(name: 'away_from') NullableDate? awayFrom,
    @JsonKey(name: 'away_until') NullableDate? awayUntil,
  }) = _UpdateMeRequest;

  factory UpdateMeRequest.fromJson(Map<String, Object?> json) =>
      _$UpdateMeRequestFromJson(json);
}
