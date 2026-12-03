// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pay_to.freezed.dart';
part 'pay_to.g.dart';

@Freezed()
abstract class PayTo with _$PayTo {
  const factory PayTo({
    @JsonKey(name: 'member_id') required String memberId,
    @JsonKey(name: 'amount_cents') required int amountCents,
  }) = _PayTo;

  factory PayTo.fromJson(Map<String, Object?> json) => _$PayToFromJson(json);
}
