// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'join_string.dart';

part 'join_preview_request.freezed.dart';
part 'join_preview_request.g.dart';

@Freezed()
abstract class JoinPreviewRequest with _$JoinPreviewRequest {
  const factory JoinPreviewRequest({required JoinString join}) =
      _JoinPreviewRequest;

  factory JoinPreviewRequest.fromJson(Map<String, Object?> json) =>
      _$JoinPreviewRequestFromJson(json);
}
