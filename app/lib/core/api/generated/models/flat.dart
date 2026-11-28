// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'flat.freezed.dart';
part 'flat.g.dart';

/// The flat's display name is free text; its 4-word code is only the invite.
@Freezed()
abstract class Flat with _$Flat {
  const factory Flat({
    required String id,

    /// Display name chosen by the members (shown on top of every screen). The server stores it.
    /// in plain text, so it should not be the street address: the address is the secret that.
    /// protects the flat info (vault).
    ///
    required String name,

    /// The 4-word flat code (the invite), lowercase and hyphen-separated.
    required String code,

    /// Invite link, if the server knows its public web URL.
    @JsonKey(name: 'join_url') required String? joinUrl,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Flat;

  factory Flat.fromJson(Map<String, Object?> json) => _$FlatFromJson(json);
}
