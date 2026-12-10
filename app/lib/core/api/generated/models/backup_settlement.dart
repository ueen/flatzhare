// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_settlement.freezed.dart';
part 'backup_settlement.g.dart';

@Freezed()
abstract class BackupSettlement with _$BackupSettlement {
  const factory BackupSettlement({
    @JsonKey(name: 'from_id') required String fromId,
    @JsonKey(name: 'to_id') required String toId,
    @JsonKey(name: 'amount_cents') required int amountCents,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _BackupSettlement;

  factory BackupSettlement.fromJson(Map<String, Object?> json) =>
      _$BackupSettlementFromJson(json);
}
