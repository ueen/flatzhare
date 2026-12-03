// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'tally_mark_request.freezed.dart';
part 'tally_mark_request.g.dart';

@Freezed()
abstract class TallyMarkRequest with _$TallyMarkRequest {
  const factory TallyMarkRequest({
    /// Who did it; default the caller.
    @JsonKey(name: 'member_id') String? memberId,
  }) = _TallyMarkRequest;

  factory TallyMarkRequest.fromJson(Map<String, Object?> json) =>
      _$TallyMarkRequestFromJson(json);
}
