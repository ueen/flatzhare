// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'flat_deletion.dart';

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

    /// Counts invitation code changes. The server never knows the code itself; members' devices.
    /// remember it with this number, and a different number means the remembered code is out.
    /// of date. 0 means the flat has no code yet (flats from before codes were made on the device).
    ///
    @JsonKey(name: 'code_rev') required int codeRev,

    /// An open request to delete the flat, or null.
    required FlatDeletion? deletion,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    required int version,
  }) = _Flat;

  factory Flat.fromJson(Map<String, Object?> json) => _$FlatFromJson(json);
}
