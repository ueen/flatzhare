// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cents.dart';

part 'transfer.freezed.dart';
part 'transfer.g.dart';

@Freezed()
abstract class Transfer with _$Transfer {
  const factory Transfer({
    @JsonKey(name: 'from_id') required String fromId,
    @JsonKey(name: 'to_id') required String toId,
    @JsonKey(name: 'amount_cents') required Cents amountCents,
  }) = _Transfer;

  factory Transfer.fromJson(Map<String, Object?> json) =>
      _$TransferFromJson(json);
}
