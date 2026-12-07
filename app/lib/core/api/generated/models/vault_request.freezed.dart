// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultRequest {

 String get id;/// Who asks.
@JsonKey(name: 'member_id') String get memberId;@JsonKey(name: 'device_id') String get deviceId; VaultKey get pubkey; VaultRequestStatus get status;/// The member who answered or declined.
@JsonKey(name: 'closed_by') String? get closedBy; VaultKey? get ephemeral;/// The address box sealed to the caller's device, if any.
 String? get box;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of VaultRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultRequestCopyWith<VaultRequest> get copyWith => _$VaultRequestCopyWithImpl<VaultRequest>(this as VaultRequest, _$identity);

  /// Serializes this VaultRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey)&&(identical(other.status, status) || other.status == status)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,memberId,deviceId,pubkey,status,closedBy,ephemeral,box,createdAt,expiresAt);

@override
String toString() {
  return 'VaultRequest(id: $id, memberId: $memberId, deviceId: $deviceId, pubkey: $pubkey, status: $status, closedBy: $closedBy, ephemeral: $ephemeral, box: $box, createdAt: $createdAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $VaultRequestCopyWith<$Res>  {
  factory $VaultRequestCopyWith(VaultRequest value, $Res Function(VaultRequest) _then) = _$VaultRequestCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'device_id') String deviceId, VaultKey pubkey, VaultRequestStatus status,@JsonKey(name: 'closed_by') String? closedBy, VaultKey? ephemeral, String? box,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$VaultRequestCopyWithImpl<$Res>
    implements $VaultRequestCopyWith<$Res> {
  _$VaultRequestCopyWithImpl(this._self, this._then);

  final VaultRequest _self;
  final $Res Function(VaultRequest) _then;

/// Create a copy of VaultRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? memberId = null,Object? deviceId = null,Object? pubkey = null,Object? status = null,Object? closedBy = freezed,Object? ephemeral = freezed,Object? box = freezed,Object? createdAt = null,Object? expiresAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VaultRequestStatus,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,ephemeral: freezed == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey?,box: freezed == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultRequest].
extension VaultRequestPatterns on VaultRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultRequest value)  $default,){
final _that = this;
switch (_that) {
case _VaultRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultRequest value)?  $default,){
final _that = this;
switch (_that) {
case _VaultRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'device_id')  String deviceId,  VaultKey pubkey,  VaultRequestStatus status, @JsonKey(name: 'closed_by')  String? closedBy,  VaultKey? ephemeral,  String? box, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultRequest() when $default != null:
return $default(_that.id,_that.memberId,_that.deviceId,_that.pubkey,_that.status,_that.closedBy,_that.ephemeral,_that.box,_that.createdAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'device_id')  String deviceId,  VaultKey pubkey,  VaultRequestStatus status, @JsonKey(name: 'closed_by')  String? closedBy,  VaultKey? ephemeral,  String? box, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _VaultRequest():
return $default(_that.id,_that.memberId,_that.deviceId,_that.pubkey,_that.status,_that.closedBy,_that.ephemeral,_that.box,_that.createdAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'device_id')  String deviceId,  VaultKey pubkey,  VaultRequestStatus status, @JsonKey(name: 'closed_by')  String? closedBy,  VaultKey? ephemeral,  String? box, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _VaultRequest() when $default != null:
return $default(_that.id,_that.memberId,_that.deviceId,_that.pubkey,_that.status,_that.closedBy,_that.ephemeral,_that.box,_that.createdAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultRequest implements VaultRequest {
  const _VaultRequest({required this.id, @JsonKey(name: 'member_id') required this.memberId, @JsonKey(name: 'device_id') required this.deviceId, required this.pubkey, required this.status, @JsonKey(name: 'closed_by') required this.closedBy, required this.ephemeral, required this.box, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _VaultRequest.fromJson(Map<String, dynamic> json) => _$VaultRequestFromJson(json);

@override final  String id;
/// Who asks.
@override@JsonKey(name: 'member_id') final  String memberId;
@override@JsonKey(name: 'device_id') final  String deviceId;
@override final  VaultKey pubkey;
@override final  VaultRequestStatus status;
/// The member who answered or declined.
@override@JsonKey(name: 'closed_by') final  String? closedBy;
@override final  VaultKey? ephemeral;
/// The address box sealed to the caller's device, if any.
@override final  String? box;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of VaultRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultRequestCopyWith<_VaultRequest> get copyWith => __$VaultRequestCopyWithImpl<_VaultRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey)&&(identical(other.status, status) || other.status == status)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,memberId,deviceId,pubkey,status,closedBy,ephemeral,box,createdAt,expiresAt);

@override
String toString() {
  return 'VaultRequest(id: $id, memberId: $memberId, deviceId: $deviceId, pubkey: $pubkey, status: $status, closedBy: $closedBy, ephemeral: $ephemeral, box: $box, createdAt: $createdAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$VaultRequestCopyWith<$Res> implements $VaultRequestCopyWith<$Res> {
  factory _$VaultRequestCopyWith(_VaultRequest value, $Res Function(_VaultRequest) _then) = __$VaultRequestCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'device_id') String deviceId, VaultKey pubkey, VaultRequestStatus status,@JsonKey(name: 'closed_by') String? closedBy, VaultKey? ephemeral, String? box,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$VaultRequestCopyWithImpl<$Res>
    implements _$VaultRequestCopyWith<$Res> {
  __$VaultRequestCopyWithImpl(this._self, this._then);

  final _VaultRequest _self;
  final $Res Function(_VaultRequest) _then;

/// Create a copy of VaultRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? memberId = null,Object? deviceId = null,Object? pubkey = null,Object? status = null,Object? closedBy = freezed,Object? ephemeral = freezed,Object? box = freezed,Object? createdAt = null,Object? expiresAt = null,}) {
  return _then(_VaultRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VaultRequestStatus,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,ephemeral: freezed == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey?,box: freezed == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
