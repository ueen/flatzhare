// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

/// equal: everyone shares equally. area: members set by hand (amount_cents or percent of the whole amount) keep that share; of the rest, the common space is split equally between the others and the remainder by room_m2. The common space is (total_area_m2 − all rooms) ÷ total_area_m2 when total_area_m2 is set, else equal_share_pct %. percent: by fixed percentages (adding up to 100). income: by net income. Shares are rounded to cents by the largest remainder. Members listed who have left drop out and the others share their part.
@JsonEnum()
enum CostSplitMode {
  @JsonValue('equal')
  equal('equal'),
  @JsonValue('area')
  area('area'),
  @JsonValue('percent')
  percent('percent'),
  @JsonValue('income')
  income('income'),

  /// Default value for all unparsed values, allows backward compatibility when adding new values on the backend.
  $unknown(null);

  const CostSplitMode(this.json);

  factory CostSplitMode.fromJson(String json) =>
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
  static List<CostSplitMode> get $valuesDefined =>
      values.where((value) => value != $unknown).toList();
}
