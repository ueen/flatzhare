// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flat_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InfoEntry _$InfoEntryFromJson(Map<String, dynamic> json) => _InfoEntry(
  id: json['id'] as String,
  kind: $enumDecodeNullable(_$InfoKindEnumMap, json['kind']) ?? InfoKind.note,
  title: json['title'] as String? ?? '',
  text: json['text'] as String? ?? '',
  ssid: json['ssid'] as String? ?? '',
  password: json['password'] as String? ?? '',
  security:
      $enumDecodeNullable(_$WifiSecurityEnumMap, json['security']) ??
      WifiSecurity.wpa,
  updatedAt: (json['updatedAt'] as num).toInt(),
  updatedBy: json['updatedBy'] as String?,
  deleted: json['deleted'] as bool? ?? false,
);

Map<String, dynamic> _$InfoEntryToJson(_InfoEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$InfoKindEnumMap[instance.kind]!,
      'title': instance.title,
      'text': instance.text,
      'ssid': instance.ssid,
      'password': instance.password,
      'security': _$WifiSecurityEnumMap[instance.security]!,
      'updatedAt': instance.updatedAt,
      'updatedBy': instance.updatedBy,
      'deleted': instance.deleted,
    };

const _$InfoKindEnumMap = {InfoKind.note: 'note', InfoKind.wifi: 'wifi'};

const _$WifiSecurityEnumMap = {
  WifiSecurity.wpa: 'WPA',
  WifiSecurity.wep: 'WEP',
  WifiSecurity.none: 'nopass',
};

_FlatInfo _$FlatInfoFromJson(Map<String, dynamic> json) => _FlatInfo(
  flatId: json['flatId'] as String,
  address: json['address'] as String? ?? '',
  addressUpdatedAt: (json['addressUpdatedAt'] as num?)?.toInt() ?? 0,
  entries:
      (json['entries'] as List<dynamic>?)
          ?.map((e) => InfoEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <InfoEntry>[],
);

Map<String, dynamic> _$FlatInfoToJson(_FlatInfo instance) => <String, dynamic>{
  'flatId': instance.flatId,
  'address': instance.address,
  'addressUpdatedAt': instance.addressUpdatedAt,
  'entries': instance.entries.map((e) => e.toJson()).toList(),
};
