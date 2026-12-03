// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'join_flat_request.freezed.dart';
part 'join_flat_request.g.dart';

@Freezed()
abstract class JoinFlatRequest with _$JoinFlatRequest {
  const factory JoinFlatRequest({
    /// 4 words; case and separators (space, hyphen, dot) don't matter.
    required String code,

    /// Join as this flatmate (one of JoinPreview.open_members).
    @JsonKey(name: 'member_id') String? memberId,

    /// Required without member_id.
    @JsonKey(name: 'member_name') String? memberName,
  }) = _JoinFlatRequest;

  factory JoinFlatRequest.fromJson(Map<String, Object?> json) =>
      _$JoinFlatRequestFromJson(json);
}
