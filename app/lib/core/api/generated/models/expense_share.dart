// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';

part 'expense_share.freezed.dart';
part 'expense_share.g.dart';

@Freezed()
abstract class ExpenseShare with _$ExpenseShare {
  const factory ExpenseShare({
    @JsonKey(name: 'member_id') required String memberId,
    @JsonKey(name: 'share_cents') required Cents shareCents,
  }) = _ExpenseShare;

  factory ExpenseShare.fromJson(Map<String, Object?> json) =>
      _$ExpenseShareFromJson(json);
}
