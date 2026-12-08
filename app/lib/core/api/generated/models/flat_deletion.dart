// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'flat_deletion.freezed.dart';
part 'flat_deletion.g.dart';

@Freezed()
abstract class FlatDeletion with _$FlatDeletion {
  const factory FlatDeletion({
    /// Member id of the member who asked.
    @JsonKey(name: 'requested_by') required String requestedBy,

    /// The request lapses at this time unless someone confirms it.
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _FlatDeletion;

  factory FlatDeletion.fromJson(Map<String, Object?> json) =>
      _$FlatDeletionFromJson(json);
}
