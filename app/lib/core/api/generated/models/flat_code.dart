// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'flat_code.freezed.dart';
part 'flat_code.g.dart';

@Freezed()
abstract class FlatCode with _$FlatCode {
  const factory FlatCode({
    required String code,
    @JsonKey(name: 'join_url') required String? joinUrl,
  }) = _FlatCode;

  factory FlatCode.fromJson(Map<String, Object?> json) =>
      _$FlatCodeFromJson(json);
}
