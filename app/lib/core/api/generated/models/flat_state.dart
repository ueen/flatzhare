// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'flat.dart';
import 'member.dart';

part 'flat_state.freezed.dart';
part 'flat_state.g.dart';

@Freezed()
abstract class FlatState with _$FlatState {
  const factory FlatState({
    /// The caller's member id.
    @JsonKey(name: 'me_id') required String meId,
    required Flat flat,
    required List<Member> members,
  }) = _FlatState;

  factory FlatState.fromJson(Map<String, Object?> json) =>
      _$FlatStateFromJson(json);
}
