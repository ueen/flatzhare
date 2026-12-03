// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'open_member.freezed.dart';
part 'open_member.g.dart';

@Freezed()
abstract class OpenMember with _$OpenMember {
  const factory OpenMember({required String id, required String name}) =
      _OpenMember;

  factory OpenMember.fromJson(Map<String, Object?> json) =>
      _$OpenMemberFromJson(json);
}
