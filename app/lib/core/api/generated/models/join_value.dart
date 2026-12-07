// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'join_string.dart';

part 'join_value.freezed.dart';
part 'join_value.g.dart';

@Freezed()
abstract class JoinValue with _$JoinValue {
  const factory JoinValue({required JoinString join}) = _JoinValue;

  factory JoinValue.fromJson(Map<String, Object?> json) =>
      _$JoinValueFromJson(json);
}
