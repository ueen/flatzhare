// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InfoEntry {

 String get id; InfoKind get kind; String get title; String get text; String get ssid; String get password; WifiSecurity get security; int get updatedAt; String? get updatedBy; bool get deleted;
/// Create a copy of InfoEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InfoEntryCopyWith<InfoEntry> get copyWith => _$InfoEntryCopyWithImpl<InfoEntry>(this as InfoEntry, _$identity);

  /// Serializes this InfoEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InfoEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text)&&(identical(other.ssid, ssid) || other.ssid == ssid)&&(identical(other.password, password) || other.password == password)&&(identical(other.security, security) || other.security == security)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,title,text,ssid,password,security,updatedAt,updatedBy,deleted);

@override
String toString() {
  return 'InfoEntry(id: $id, kind: $kind, title: $title, text: $text, ssid: $ssid, password: $password, security: $security, updatedAt: $updatedAt, updatedBy: $updatedBy, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class $InfoEntryCopyWith<$Res>  {
  factory $InfoEntryCopyWith(InfoEntry value, $Res Function(InfoEntry) _then) = _$InfoEntryCopyWithImpl;
@useResult
$Res call({
 String id, InfoKind kind, String title, String text, String ssid, String password, WifiSecurity security, int updatedAt, String? updatedBy, bool deleted
});




}
/// @nodoc
class _$InfoEntryCopyWithImpl<$Res>
    implements $InfoEntryCopyWith<$Res> {
  _$InfoEntryCopyWithImpl(this._self, this._then);

  final InfoEntry _self;
  final $Res Function(InfoEntry) _then;

/// Create a copy of InfoEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? text = null,Object? ssid = null,Object? password = null,Object? security = null,Object? updatedAt = null,Object? updatedBy = freezed,Object? deleted = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InfoKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,ssid: null == ssid ? _self.ssid : ssid // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as WifiSecurity,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as int,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [InfoEntry].
extension InfoEntryPatterns on InfoEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InfoEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InfoEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InfoEntry value)  $default,){
final _that = this;
switch (_that) {
case _InfoEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InfoEntry value)?  $default,){
final _that = this;
switch (_that) {
case _InfoEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  InfoKind kind,  String title,  String text,  String ssid,  String password,  WifiSecurity security,  int updatedAt,  String? updatedBy,  bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InfoEntry() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.text,_that.ssid,_that.password,_that.security,_that.updatedAt,_that.updatedBy,_that.deleted);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  InfoKind kind,  String title,  String text,  String ssid,  String password,  WifiSecurity security,  int updatedAt,  String? updatedBy,  bool deleted)  $default,) {final _that = this;
switch (_that) {
case _InfoEntry():
return $default(_that.id,_that.kind,_that.title,_that.text,_that.ssid,_that.password,_that.security,_that.updatedAt,_that.updatedBy,_that.deleted);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  InfoKind kind,  String title,  String text,  String ssid,  String password,  WifiSecurity security,  int updatedAt,  String? updatedBy,  bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _InfoEntry() when $default != null:
return $default(_that.id,_that.kind,_that.title,_that.text,_that.ssid,_that.password,_that.security,_that.updatedAt,_that.updatedBy,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InfoEntry extends InfoEntry {
  const _InfoEntry({required this.id, this.kind = InfoKind.note, this.title = '', this.text = '', this.ssid = '', this.password = '', this.security = WifiSecurity.wpa, required this.updatedAt, this.updatedBy, this.deleted = false}): super._();
  factory _InfoEntry.fromJson(Map<String, dynamic> json) => _$InfoEntryFromJson(json);

@override final  String id;
@override@JsonKey() final  InfoKind kind;
@override@JsonKey() final  String title;
@override@JsonKey() final  String text;
@override@JsonKey() final  String ssid;
@override@JsonKey() final  String password;
@override@JsonKey() final  WifiSecurity security;
@override final  int updatedAt;
@override final  String? updatedBy;
@override@JsonKey() final  bool deleted;

/// Create a copy of InfoEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InfoEntryCopyWith<_InfoEntry> get copyWith => __$InfoEntryCopyWithImpl<_InfoEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InfoEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InfoEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text)&&(identical(other.ssid, ssid) || other.ssid == ssid)&&(identical(other.password, password) || other.password == password)&&(identical(other.security, security) || other.security == security)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,kind,title,text,ssid,password,security,updatedAt,updatedBy,deleted);

@override
String toString() {
  return 'InfoEntry(id: $id, kind: $kind, title: $title, text: $text, ssid: $ssid, password: $password, security: $security, updatedAt: $updatedAt, updatedBy: $updatedBy, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$InfoEntryCopyWith<$Res> implements $InfoEntryCopyWith<$Res> {
  factory _$InfoEntryCopyWith(_InfoEntry value, $Res Function(_InfoEntry) _then) = __$InfoEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, InfoKind kind, String title, String text, String ssid, String password, WifiSecurity security, int updatedAt, String? updatedBy, bool deleted
});




}
/// @nodoc
class __$InfoEntryCopyWithImpl<$Res>
    implements _$InfoEntryCopyWith<$Res> {
  __$InfoEntryCopyWithImpl(this._self, this._then);

  final _InfoEntry _self;
  final $Res Function(_InfoEntry) _then;

/// Create a copy of InfoEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? title = null,Object? text = null,Object? ssid = null,Object? password = null,Object? security = null,Object? updatedAt = null,Object? updatedBy = freezed,Object? deleted = null,}) {
  return _then(_InfoEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InfoKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,ssid: null == ssid ? _self.ssid : ssid // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as WifiSecurity,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as int,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$FlatInfo {

/// The flat it belongs to; a copy from another flat is ignored.
 String get flatId;/// The flat's address. New flatmates type it when they ask for the flat
/// info, and members compare it before sending (see PROTOCOL-vault.md).
 String get address; int get addressUpdatedAt; List<InfoEntry> get entries;/// The devices flatmates approved: they get every change without anyone
/// tapping. Travels only inside the encrypted info, so the server can't
/// add to it.
 List<TrustedDevice> get devices;
/// Create a copy of FlatInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatInfoCopyWith<FlatInfo> get copyWith => _$FlatInfoCopyWithImpl<FlatInfo>(this as FlatInfo, _$identity);

  /// Serializes this FlatInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlatInfo&&(identical(other.flatId, flatId) || other.flatId == flatId)&&(identical(other.address, address) || other.address == address)&&(identical(other.addressUpdatedAt, addressUpdatedAt) || other.addressUpdatedAt == addressUpdatedAt)&&const DeepCollectionEquality().equals(other.entries, entries)&&const DeepCollectionEquality().equals(other.devices, devices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatId,address,addressUpdatedAt,const DeepCollectionEquality().hash(entries),const DeepCollectionEquality().hash(devices));

@override
String toString() {
  return 'FlatInfo(flatId: $flatId, address: $address, addressUpdatedAt: $addressUpdatedAt, entries: $entries, devices: $devices)';
}


}

/// @nodoc
abstract mixin class $FlatInfoCopyWith<$Res>  {
  factory $FlatInfoCopyWith(FlatInfo value, $Res Function(FlatInfo) _then) = _$FlatInfoCopyWithImpl;
@useResult
$Res call({
 String flatId, String address, int addressUpdatedAt, List<InfoEntry> entries, List<TrustedDevice> devices
});




}
/// @nodoc
class _$FlatInfoCopyWithImpl<$Res>
    implements $FlatInfoCopyWith<$Res> {
  _$FlatInfoCopyWithImpl(this._self, this._then);

  final FlatInfo _self;
  final $Res Function(FlatInfo) _then;

/// Create a copy of FlatInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? flatId = null,Object? address = null,Object? addressUpdatedAt = null,Object? entries = null,Object? devices = null,}) {
  return _then(_self.copyWith(
flatId: null == flatId ? _self.flatId : flatId // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,addressUpdatedAt: null == addressUpdatedAt ? _self.addressUpdatedAt : addressUpdatedAt // ignore: cast_nullable_to_non_nullable
as int,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<InfoEntry>,devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as List<TrustedDevice>,
  ));
}

}


/// Adds pattern-matching-related methods to [FlatInfo].
extension FlatInfoPatterns on FlatInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlatInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlatInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlatInfo value)  $default,){
final _that = this;
switch (_that) {
case _FlatInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlatInfo value)?  $default,){
final _that = this;
switch (_that) {
case _FlatInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String flatId,  String address,  int addressUpdatedAt,  List<InfoEntry> entries,  List<TrustedDevice> devices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlatInfo() when $default != null:
return $default(_that.flatId,_that.address,_that.addressUpdatedAt,_that.entries,_that.devices);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String flatId,  String address,  int addressUpdatedAt,  List<InfoEntry> entries,  List<TrustedDevice> devices)  $default,) {final _that = this;
switch (_that) {
case _FlatInfo():
return $default(_that.flatId,_that.address,_that.addressUpdatedAt,_that.entries,_that.devices);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String flatId,  String address,  int addressUpdatedAt,  List<InfoEntry> entries,  List<TrustedDevice> devices)?  $default,) {final _that = this;
switch (_that) {
case _FlatInfo() when $default != null:
return $default(_that.flatId,_that.address,_that.addressUpdatedAt,_that.entries,_that.devices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlatInfo extends FlatInfo {
  const _FlatInfo({required this.flatId, this.address = '', this.addressUpdatedAt = 0, final  List<InfoEntry> entries = const <InfoEntry>[], final  List<TrustedDevice> devices = const <TrustedDevice>[]}): _entries = entries,_devices = devices,super._();
  factory _FlatInfo.fromJson(Map<String, dynamic> json) => _$FlatInfoFromJson(json);

/// The flat it belongs to; a copy from another flat is ignored.
@override final  String flatId;
/// The flat's address. New flatmates type it when they ask for the flat
/// info, and members compare it before sending (see PROTOCOL-vault.md).
@override@JsonKey() final  String address;
@override@JsonKey() final  int addressUpdatedAt;
 final  List<InfoEntry> _entries;
@override@JsonKey() List<InfoEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// The devices flatmates approved: they get every change without anyone
/// tapping. Travels only inside the encrypted info, so the server can't
/// add to it.
 final  List<TrustedDevice> _devices;
/// The devices flatmates approved: they get every change without anyone
/// tapping. Travels only inside the encrypted info, so the server can't
/// add to it.
@override@JsonKey() List<TrustedDevice> get devices {
  if (_devices is EqualUnmodifiableListView) return _devices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_devices);
}


/// Create a copy of FlatInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatInfoCopyWith<_FlatInfo> get copyWith => __$FlatInfoCopyWithImpl<_FlatInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlatInfo&&(identical(other.flatId, flatId) || other.flatId == flatId)&&(identical(other.address, address) || other.address == address)&&(identical(other.addressUpdatedAt, addressUpdatedAt) || other.addressUpdatedAt == addressUpdatedAt)&&const DeepCollectionEquality().equals(other._entries, _entries)&&const DeepCollectionEquality().equals(other._devices, _devices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatId,address,addressUpdatedAt,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_devices));

@override
String toString() {
  return 'FlatInfo(flatId: $flatId, address: $address, addressUpdatedAt: $addressUpdatedAt, entries: $entries, devices: $devices)';
}


}

/// @nodoc
abstract mixin class _$FlatInfoCopyWith<$Res> implements $FlatInfoCopyWith<$Res> {
  factory _$FlatInfoCopyWith(_FlatInfo value, $Res Function(_FlatInfo) _then) = __$FlatInfoCopyWithImpl;
@override @useResult
$Res call({
 String flatId, String address, int addressUpdatedAt, List<InfoEntry> entries, List<TrustedDevice> devices
});




}
/// @nodoc
class __$FlatInfoCopyWithImpl<$Res>
    implements _$FlatInfoCopyWith<$Res> {
  __$FlatInfoCopyWithImpl(this._self, this._then);

  final _FlatInfo _self;
  final $Res Function(_FlatInfo) _then;

/// Create a copy of FlatInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? flatId = null,Object? address = null,Object? addressUpdatedAt = null,Object? entries = null,Object? devices = null,}) {
  return _then(_FlatInfo(
flatId: null == flatId ? _self.flatId : flatId // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,addressUpdatedAt: null == addressUpdatedAt ? _self.addressUpdatedAt : addressUpdatedAt // ignore: cast_nullable_to_non_nullable
as int,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<InfoEntry>,devices: null == devices ? _self._devices : devices // ignore: cast_nullable_to_non_nullable
as List<TrustedDevice>,
  ));
}


}


/// @nodoc
mixin _$TrustedDevice {

 String get pubkey; String get memberId; bool get removed;
/// Create a copy of TrustedDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrustedDeviceCopyWith<TrustedDevice> get copyWith => _$TrustedDeviceCopyWithImpl<TrustedDevice>(this as TrustedDevice, _$identity);

  /// Serializes this TrustedDevice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrustedDevice&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.removed, removed) || other.removed == removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pubkey,memberId,removed);

@override
String toString() {
  return 'TrustedDevice(pubkey: $pubkey, memberId: $memberId, removed: $removed)';
}


}

/// @nodoc
abstract mixin class $TrustedDeviceCopyWith<$Res>  {
  factory $TrustedDeviceCopyWith(TrustedDevice value, $Res Function(TrustedDevice) _then) = _$TrustedDeviceCopyWithImpl;
@useResult
$Res call({
 String pubkey, String memberId, bool removed
});




}
/// @nodoc
class _$TrustedDeviceCopyWithImpl<$Res>
    implements $TrustedDeviceCopyWith<$Res> {
  _$TrustedDeviceCopyWithImpl(this._self, this._then);

  final TrustedDevice _self;
  final $Res Function(TrustedDevice) _then;

/// Create a copy of TrustedDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pubkey = null,Object? memberId = null,Object? removed = null,}) {
  return _then(_self.copyWith(
pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TrustedDevice].
extension TrustedDevicePatterns on TrustedDevice {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrustedDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrustedDevice() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrustedDevice value)  $default,){
final _that = this;
switch (_that) {
case _TrustedDevice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrustedDevice value)?  $default,){
final _that = this;
switch (_that) {
case _TrustedDevice() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pubkey,  String memberId,  bool removed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrustedDevice() when $default != null:
return $default(_that.pubkey,_that.memberId,_that.removed);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pubkey,  String memberId,  bool removed)  $default,) {final _that = this;
switch (_that) {
case _TrustedDevice():
return $default(_that.pubkey,_that.memberId,_that.removed);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pubkey,  String memberId,  bool removed)?  $default,) {final _that = this;
switch (_that) {
case _TrustedDevice() when $default != null:
return $default(_that.pubkey,_that.memberId,_that.removed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TrustedDevice implements TrustedDevice {
  const _TrustedDevice({required this.pubkey, required this.memberId, this.removed = false});
  factory _TrustedDevice.fromJson(Map<String, dynamic> json) => _$TrustedDeviceFromJson(json);

@override final  String pubkey;
@override final  String memberId;
@override@JsonKey() final  bool removed;

/// Create a copy of TrustedDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrustedDeviceCopyWith<_TrustedDevice> get copyWith => __$TrustedDeviceCopyWithImpl<_TrustedDevice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrustedDeviceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrustedDevice&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.removed, removed) || other.removed == removed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pubkey,memberId,removed);

@override
String toString() {
  return 'TrustedDevice(pubkey: $pubkey, memberId: $memberId, removed: $removed)';
}


}

/// @nodoc
abstract mixin class _$TrustedDeviceCopyWith<$Res> implements $TrustedDeviceCopyWith<$Res> {
  factory _$TrustedDeviceCopyWith(_TrustedDevice value, $Res Function(_TrustedDevice) _then) = __$TrustedDeviceCopyWithImpl;
@override @useResult
$Res call({
 String pubkey, String memberId, bool removed
});




}
/// @nodoc
class __$TrustedDeviceCopyWithImpl<$Res>
    implements _$TrustedDeviceCopyWith<$Res> {
  __$TrustedDeviceCopyWithImpl(this._self, this._then);

  final _TrustedDevice _self;
  final $Res Function(_TrustedDevice) _then;

/// Create a copy of TrustedDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pubkey = null,Object? memberId = null,Object? removed = null,}) {
  return _then(_TrustedDevice(
pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
