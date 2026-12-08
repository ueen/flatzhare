// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'member_status.dart';
import 'nullable_date.dart';

part 'member.freezed.dart';
part 'member.g.dart';

@Freezed()
abstract class Member with _$Member {
  const factory Member({
    required String id,
    required String name,
    required MemberStatus status,
    @JsonKey(name: 'away_from') required NullableDate awayFrom,
    @JsonKey(name: 'away_until') required NullableDate awayUntil,

    /// False for a flatmate added by name who hasn't opened the invite yet.
    required bool joined,

    /// How many devices are signed in as this member.
    required int logins,

    /// When the member was added to the flat.
    @JsonKey(name: 'joined_at') required DateTime joinedAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Member;

  factory Member.fromJson(Map<String, Object?> json) => _$MemberFromJson(json);
}
