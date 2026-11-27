// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FlatState _$FlatStateFromJson(Map<String, dynamic> json) => _FlatState(
  meId: json['me_id'] as String,
  flat: Flat.fromJson(json['flat'] as Map<String, dynamic>),
  members: (json['members'] as List<dynamic>)
      .map((e) => Member.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FlatStateToJson(_FlatState instance) =>
    <String, dynamic>{
      'me_id': instance.meId,
      'flat': instance.flat.toJson(),
      'members': instance.members.map((e) => e.toJson()).toList(),
    };
