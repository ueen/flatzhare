// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'join_member.freezed.dart';
part 'join_member.g.dart';

@Freezed()
abstract class JoinMember with _$JoinMember {
  const factory JoinMember({
    required String id,
    required String name,

    /// Already uses the app on a device (false = added by name only).
    required bool joined,
  }) = _JoinMember;

  factory JoinMember.fromJson(Map<String, Object?> json) =>
      _$JoinMemberFromJson(json);
}
