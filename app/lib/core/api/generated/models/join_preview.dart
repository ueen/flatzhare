// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'join_member.dart';

part 'join_preview.freezed.dart';
part 'join_preview.g.dart';

@Freezed()
abstract class JoinPreview with _$JoinPreview {
  const factory JoinPreview({
    @JsonKey(name: 'flat_name') required String flatName,

    /// The flat's members, by name.
    required List<JoinMember> members,
  }) = _JoinPreview;

  factory JoinPreview.fromJson(Map<String, Object?> json) =>
      _$JoinPreviewFromJson(json);
}
