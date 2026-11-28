// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'person.freezed.dart';
part 'person.g.dart';

/// Everyone who was ever in the flat, so old expenses can show names.
@Freezed()
abstract class Person with _$Person {
  const factory Person({
    required String id,
    required String name,

    /// Left or was removed from the flat.
    required bool removed,
  }) = _Person;

  factory Person.fromJson(Map<String, Object?> json) => _$PersonFromJson(json);
}
