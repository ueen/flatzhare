// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'fixed_cost_interval.dart';

part 'fixed_cost_request.freezed.dart';
part 'fixed_cost_request.g.dart';

@Freezed()
abstract class FixedCostRequest with _$FixedCostRequest {
  const factory FixedCostRequest({
    required String title,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'split_equally') @Default(false) bool splitEqually,
    @Default(true) bool active,

    /// Who pays the landlord / provider; null or missing for nobody in particular (a flat account).
    @JsonKey(name: 'paid_by') String? paidBy,
    FixedCostInterval? interval,
  }) = _FixedCostRequest;

  factory FixedCostRequest.fromJson(Map<String, Object?> json) =>
      _$FixedCostRequestFromJson(json);
}
