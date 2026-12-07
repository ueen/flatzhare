// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'code_revision.freezed.dart';
part 'code_revision.g.dart';

@Freezed()
abstract class CodeRevision with _$CodeRevision {
  const factory CodeRevision({
    @JsonKey(name: 'code_rev') required int codeRev,
  }) = _CodeRevision;

  factory CodeRevision.fromJson(Map<String, Object?> json) =>
      _$CodeRevisionFromJson(json);
}
