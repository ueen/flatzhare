// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'settlement_request.freezed.dart';
part 'settlement_request.g.dart';

@Freezed()
abstract class SettlementRequest with _$SettlementRequest {
  const factory SettlementRequest({
    @JsonKey(name: 'from_id') required String fromId,
    @JsonKey(name: 'to_id') required String toId,
    @JsonKey(name: 'amount_cents') required int amountCents,
  }) = _SettlementRequest;

  factory SettlementRequest.fromJson(Map<String, Object?> json) =>
      _$SettlementRequestFromJson(json);
}
