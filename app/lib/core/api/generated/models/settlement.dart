// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';

part 'settlement.freezed.dart';
part 'settlement.g.dart';

@Freezed()
abstract class Settlement with _$Settlement {
  const factory Settlement({
    required String id,

    /// Who paid.
    @JsonKey(name: 'from_id') required String fromId,

    /// Who got the money.
    @JsonKey(name: 'to_id') required String toId,
    @JsonKey(name: 'amount_cents') required Cents amountCents,
    @JsonKey(name: 'created_by') required String? createdBy,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    required int version,
  }) = _Settlement;

  factory Settlement.fromJson(Map<String, Object?> json) =>
      _$SettlementFromJson(json);
}
