// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'balance.freezed.dart';
part 'balance.g.dart';

@Freezed()
abstract class Balance with _$Balance {
  const factory Balance({
    @JsonKey(name: 'member_id') required String memberId,

    /// Positive = gets money back; negative = owes.
    @JsonKey(name: 'balance_cents') required int balanceCents,
  }) = _Balance;

  factory Balance.fromJson(Map<String, Object?> json) =>
      _$BalanceFromJson(json);
}
