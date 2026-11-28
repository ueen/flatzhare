// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'code_reservation.freezed.dart';
part 'code_reservation.g.dart';

@Freezed()
abstract class CodeReservation with _$CodeReservation {
  const factory CodeReservation({
    /// 4 words, e.g. tulip-otter-maple-crane. Shown read-only; it becomes the flat's invite code.
    required String code,
    @JsonKey(name: 'expires_at') required DateTime expiresAt,
  }) = _CodeReservation;

  factory CodeReservation.fromJson(Map<String, Object?> json) =>
      _$CodeReservationFromJson(json);
}
