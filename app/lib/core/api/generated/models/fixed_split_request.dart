// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_split.dart';

part 'fixed_split_request.freezed.dart';
part 'fixed_split_request.g.dart';

@Freezed()
abstract class FixedSplitRequest with _$FixedSplitRequest {
  const factory FixedSplitRequest({
    required CostSplit split,
    @JsonKey(name: 'buffer_cents') @Default(0) int bufferCents,
  }) = _FixedSplitRequest;

  factory FixedSplitRequest.fromJson(Map<String, Object?> json) =>
      _$FixedSplitRequestFromJson(json);
}
