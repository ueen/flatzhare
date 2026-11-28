// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'money_action.dart';

part 'money_event.freezed.dart';
part 'money_event.g.dart';

/// One line of the money history (who changed what).
@Freezed()
abstract class MoneyEvent with _$MoneyEvent {
  const factory MoneyEvent({
    required String id,
    required DateTime at,

    /// The member, or null when the server booked a fixed cost.
    required String? by,
    required MoneyAction action,
    required String? title,
    @JsonKey(name: 'amount_cents') required int? amountCents,

    /// For edits, the amount before.
    @JsonKey(name: 'previous_amount_cents') required int? previousAmountCents,

    /// For settlements.
    @JsonKey(name: 'from_id') required String? fromId,

    /// For settlements.
    @JsonKey(name: 'to_id') required String? toId,
  }) = _MoneyEvent;

  factory MoneyEvent.fromJson(Map<String, Object?> json) =>
      _$MoneyEventFromJson(json);
}
