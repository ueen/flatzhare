// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'change_scope.dart';

part 'changes.freezed.dart';
part 'changes.g.dart';

@Freezed()
abstract class Changes with _$Changes {
  const factory Changes({
    /// Pass as `since` next time.
    required int cursor,
    required List<ChangeScope> changed,
  }) = _Changes;

  factory Changes.fromJson(Map<String, Object?> json) =>
      _$ChangesFromJson(json);
}
