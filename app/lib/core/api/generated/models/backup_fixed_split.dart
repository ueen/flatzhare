// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_split.dart';

part 'backup_fixed_split.freezed.dart';
part 'backup_fixed_split.g.dart';

@Freezed()
abstract class BackupFixedSplit with _$BackupFixedSplit {
  const factory BackupFixedSplit({
    CostSplit? split,
    @JsonKey(name: 'buffer_cents') int? bufferCents,
  }) = _BackupFixedSplit;

  factory BackupFixedSplit.fromJson(Map<String, Object?> json) =>
      _$BackupFixedSplitFromJson(json);
}
