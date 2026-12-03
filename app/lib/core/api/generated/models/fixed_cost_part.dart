// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'fixed_cost_part.freezed.dart';
part 'fixed_cost_part.g.dart';

@Freezed()
abstract class FixedCostPart with _$FixedCostPart {
  const factory FixedCostPart({
    required String label,
    @JsonKey(name: 'amount_cents') required int amountCents,
  }) = _FixedCostPart;

  factory FixedCostPart.fromJson(Map<String, Object?> json) =>
      _$FixedCostPartFromJson(json);
}
