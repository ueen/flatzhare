// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// A part of the flat's data that can change. New scopes are added over time.
@JsonEnum()
enum ChangeScope {
  @JsonValue('flat')
  flat('flat'),
  @JsonValue('todos')
  todos('todos'),
  @JsonValue('money')
  money('money'),
  @JsonValue('cleaning')
  cleaning('cleaning'),
  @JsonValue('vault')
  vault('vault'),

  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const ChangeScope(this.json);

  factory ChangeScope.fromJson(String json) =>
      values.firstWhere((e) => e.json == json, orElse: () => $unknown);

  final String? json;
  String toJson() {
    final value = json;
    if (value == null) {
      throw StateError(
        'Cannot convert enum value with null JSON representation to String. '
        'This usually happens for \$unknown or @JsonValue(null) entries.',
      );
    }
    return value as String;
  }

  @override
  String toString() => json?.toString() ?? super.toString();

  /// Returns all defined enum values excluding the $unknown value.
  static List<ChangeScope> get $valuesDefined =>
      values.where((value) => value != $unknown).toList();
}
