// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'flat.freezed.dart';
part 'flat.g.dart';

/// A flat has no free-text name; the app shows its 4-word code as its name.
@Freezed()
abstract class Flat with _$Flat {
  const factory Flat({
    required String id,

    /// The 4-word flat code, lowercase and hyphen-separated. Also the flat's display name.
    required String code,

    /// Invite link, if the server knows its public web URL.
    @JsonKey(name: 'join_url') required String? joinUrl,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Flat;

  factory Flat.fromJson(Map<String, Object?> json) => _$FlatFromJson(json);
}
